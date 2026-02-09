locals {
  ip_address = var.create_static_ip ? google_compute_global_address.default[0].address : split("/", var.existing_static_ip_address)[9]
}

# ----------------------------------
# ---   HOST PROJECT RESOURCES   ---
# ----------------------------------

resource "google_compute_global_address" "default" {
  count   = var.create_static_ip ? 1 : 0
  project = var.host_project_id
  name    = "${var.prefix}-${var.name}-static-ip"

  lifecycle {
    prevent_destroy = true
  }
}

resource "google_compute_url_map" "https_redirect" {
  count   = var.enable_http_to_https_redirect ? 1 : 0
  project = var.host_project_id
  name    = "${var.prefix}-${var.name}-http-to-https-redirect"
  default_url_redirect {
    https_redirect         = true
    strip_query            = false
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
  }
}

resource "google_compute_url_map" "application_url_map" {
  project         = var.host_project_id
  name            = "${var.prefix}-${var.name}-ext-lb"
  description     = "Global External Application Load Balancer for ${var.name}"
  default_service = google_compute_backend_service.services[var.default_backend_key].id

  dynamic "host_rule" {
    for_each = { for i, rule in var.routing_rules : i => rule }
    content {
      hosts        = host_rule.value.hostnames
      path_matcher = "${var.prefix}-${var.name}-pm-${format("%02d", tonumber(host_rule.key) + 1)}"
    }
  }

  dynamic "path_matcher" {
    for_each = { for i, rule in var.routing_rules : i => rule }
    content {
      name            = "${var.prefix}-${var.name}-pm-${format("%02d", tonumber(path_matcher.key) + 1)}"
      default_service = google_compute_backend_service.services[path_matcher.value.default_backend_key].id

      dynamic "path_rule" {
        for_each = length(path_matcher.value.route_rules) == 0 ? { for j, p_rule in path_matcher.value.path_rules : j => p_rule } : {}
        content {
          paths   = path_rule.value.paths
          service = google_compute_backend_service.services[path_rule.value.backend_key].id
        }
      }

      dynamic "path_rule" {
        for_each = { for j, b_rule in path_matcher.value.backend_bucket_paths : j => b_rule }
        content {
          paths   = path_rule.value.paths
          service = google_compute_backend_bucket.buckets[path_rule.value.bucket_key].id
        }
      }

      dynamic "path_rule" {
        for_each = { for j, redirect in path_matcher.value.path_redirects : j => redirect }
        content {
          paths   = redirect.value.source_paths
          service = google_compute_backend_service.services[path_matcher.value.default_backend_key].id

          url_redirect {
            path_redirect          = redirect.value.redirect_path
            redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
            strip_query            = false
          }
        }
      }

      dynamic "route_rules" {
        for_each = { for k, r_rule in path_matcher.value.route_rules : k => r_rule }
        content {
          priority = route_rules.value.priority
          service  = google_compute_backend_service.services[route_rules.value.backend_key].id

          dynamic "match_rules" {
            for_each = { for l, m_rule in route_rules.value.match_rules : l => m_rule }
            content {
              full_path_match     = try(match_rules.value.full_path_match, null)
              prefix_match        = try(match_rules.value.prefix_match, null)
              path_template_match = try(match_rules.value.path_template_match, null)
            }
          }
        }
      }
    }
  }
}


resource "google_compute_target_http_proxy" "http_proxy" {
  count   = var.enable_http_to_https_redirect ? 1 : 0
  project = var.host_project_id
  name    = "${var.prefix}-${var.name}-target-http-proxy"
  url_map = google_compute_url_map.https_redirect[0].id
}

resource "google_compute_target_https_proxy" "https_proxy" {
  project         = var.host_project_id
  name            = "${var.prefix}-${var.name}-target-https-proxy"
  url_map         = google_compute_url_map.application_url_map.id
  certificate_map = "//certificatemanager.googleapis.com/projects/${var.host_project_id}/locations/global/certificateMaps/${var.certificate_map_name}"
  ssl_policy      = var.ssl_policy
}

resource "google_compute_global_forwarding_rule" "http" {
  count                 = var.enable_http_to_https_redirect ? 1 : 0
  project               = var.host_project_id
  name                  = "${var.prefix}-${var.name}-http-forwarding-rule"
  target                = google_compute_target_http_proxy.http_proxy[0].self_link
  ip_address            = local.ip_address
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

resource "google_compute_global_forwarding_rule" "https" {
  project               = var.host_project_id
  name                  = "${var.prefix}-${var.name}-https-forwarding-rule"
  target                = google_compute_target_https_proxy.https_proxy.self_link
  ip_address            = local.ip_address
  port_range            = "443"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

# -----------------------------------
# ---   SERVICE PROJECT RESOURCES   ---
# -----------------------------------

resource "google_compute_backend_bucket" "buckets" {
  for_each         = var.backend_buckets
  project          = var.service_project_id
  name             = each.key
  description      = each.value.description
  bucket_name      = each.value.bucket_name
  enable_cdn       = each.value.enable_cdn
  compression_mode = each.value.compression_mode
}

resource "google_compute_backend_service" "services" {
  for_each              = var.backend_services
  project               = var.service_project_id
  name                  = "${var.prefix}-${each.key}-backend-service"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  protocol              = each.value.protocol
  enable_cdn            = each.value.enable_cdn
  dynamic "iap" {
    for_each = each.value.iap == null ? [] : [each.value.iap]
    content {
      enabled              = iap.value.enabled
      oauth2_client_id     = try(data.google_secret_manager_secret_version.oauth2_client_id[each.key].secret_data, null)
      oauth2_client_secret = try(data.google_secret_manager_secret_version.oauth2_client_secret[each.key].secret_data, null)
    }
  }

  backend {
    group = "https://www.googleapis.com/compute/v1/projects/${var.service_project_id}/regions/${each.value.region}/networkEndpointGroups/${each.value.neg_name}"
  }
}
