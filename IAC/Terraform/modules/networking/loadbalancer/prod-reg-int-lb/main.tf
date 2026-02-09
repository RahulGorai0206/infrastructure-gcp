locals {
  created_address    = var.int_create_address ? google_compute_address.default[0].address : null
  looked_up_address  = !var.int_create_address && var.int_address_name != null ? data.google_compute_address.existing[0].address : null
  int_static_address = coalesce(local.created_address, local.looked_up_address, var.address)
  default_backend    = var.default_service_key

  validation_certs_to_create = {
    for key, cert in var.managed_certificates : key => cert
    if cert.create_validation_record == true
  }

  dns_hostnames_to_create = {
    for key, cert in var.managed_certificates : key => cert
    if cert.create_dns_record == true
  }

  all_routes = [
    for backend_key, backend_config in var.backends : [
      for route in backend_config.route_rules : {
        key        = backend_key
        priority   = route.priority
        paths      = route.paths
        match_mode = lookup(route, "match_mode", null)
      }
    ]
  ]

  flattened_routes  = flatten(local.all_routes)
  sorted_priorities = distinct(sort([for route in local.flattened_routes : format("%05d", route.priority)]))
  sorted_routes = flatten([
    for priority_str in local.sorted_priorities : [
      for route in local.flattened_routes : route if format("%05d", route.priority) == priority_str
    ]
  ])
}

data "google_compute_address" "existing" {
  count   = !var.int_create_address && var.int_address_name != null ? 1 : 0
  project = var.host_project_id
  name    = var.int_address_name
  region  = var.region
}

resource "google_compute_address" "default" {
  count        = var.int_create_address ? 1 : 0
  project      = var.host_project_id
  name         = "${var.name}-address"
  address_type = "INTERNAL"
  subnetwork   = var.subnet_self_link
  region       = var.region
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_compute_forwarding_rule" "https" {
  project               = var.host_project_id
  name                  = "${var.name}-fr"
  region                = var.region
  ip_protocol           = "TCP"
  port_range            = "443"
  ip_address            = local.int_static_address
  target                = google_compute_region_target_https_proxy.default.self_link
  load_balancing_scheme = "INTERNAL_MANAGED"
  network               = var.network_self_link
  subnetwork            = var.subnet_self_link
  labels                = var.labels
}

resource "google_compute_region_target_https_proxy" "default" {
  project                          = var.host_project_id
  name                             = "${var.name}-https-proxy"
  region                           = var.region
  url_map                          = google_compute_region_url_map.default.self_link
  certificate_manager_certificates = [for cert in google_certificate_manager_certificate.int_cert : cert.id]
}

resource "google_compute_region_url_map" "default" {
  project         = var.host_project_id
  name            = var.name
  region          = var.region
  default_service = google_compute_region_backend_service.default[local.default_backend].self_link

  host_rule {
    hosts        = [for cert in var.managed_certificates : cert.domain_name]
    path_matcher = "${var.name}-path-matcher"
  }

  path_matcher {
    name            = "${var.name}-path-matcher"
    default_service = google_compute_region_backend_service.default[local.default_backend].self_link

    dynamic "path_rule" {
      for_each = var.enable_advanced_routing ? [] : local.sorted_routes
      content {
        paths   = path_rule.value.paths
        service = google_compute_region_backend_service.default[path_rule.value.key].self_link
      }
    }

    dynamic "route_rules" {
      for_each = var.enable_advanced_routing ? local.sorted_routes : []
      content {
        priority = route_rules.value.priority
        service  = google_compute_region_backend_service.default[route_rules.value.key].self_link
        dynamic "match_rules" {
          for_each = route_rules.value.paths
          content {
            prefix_match        = (route_rules.value.match_mode == "PREFIX_MATCH") ? match_rules.value : null
            path_template_match = (route_rules.value.match_mode == "PATH_TEMPLATE_MATCH" || route_rules.value.match_mode == null) ? match_rules.value : null
            full_path_match     = (route_rules.value.match_mode == "FULL_PATH_MATCH") ? match_rules.value : null
            regex_match         = (route_rules.value.match_mode == "REGEX_MATCH") ? match_rules.value : null
          }
        }
      }
    }
  }
}

resource "google_compute_region_backend_service" "default" {
  for_each              = var.backends
  project               = coalesce(each.value.service_project_id, var.service_project_id)
  name                  = "${each.key}-backend"
  region                = var.region
  load_balancing_scheme = "INTERNAL_MANAGED"
  protocol              = "HTTP"
  backend {
    group = "https://www.googleapis.com/compute/v1/projects/${coalesce(each.value.service_project_id, var.service_project_id)}/regions/${var.region}/networkEndpointGroups/${each.value.serverless_neg_name}"
  }
  dynamic "log_config" {
    for_each = each.value.log_config != null && each.value.log_config.enable ? [1] : []
    content {
      enable      = true
      sample_rate = each.value.log_config.sample_rate
    }
  }
}

resource "google_certificate_manager_dns_authorization" "int_cert_dns_auth" {
  for_each    = local.validation_certs_to_create
  project     = var.host_project_id
  name        = "dns-auth-${replace(each.value.domain_name, ".", "-")}"
  description = "DNS authorization for ${each.value.domain_name}"
  domain      = each.value.domain_name
  location    = var.region
}

resource "google_certificate_manager_certificate" "int_cert" {
  for_each    = local.validation_certs_to_create
  project     = var.host_project_id
  name        = each.key
  description = each.value.description
  location    = var.region
  managed {
    domains = [each.value.domain_name]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.int_cert_dns_auth[each.key].id
    ]
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "cloudflare_dns_record" "internal_lb_certificate_validation" {
  for_each = { for key, auth in google_certificate_manager_dns_authorization.int_cert_dns_auth : key => {
    config = var.managed_certificates[key]
    auth   = auth
  } }
  zone_id = coalesce(each.value.config.zone_id, var.cloudflare_zone_id)
  name    = each.value.auth.dns_resource_record[0].name
  content = each.value.auth.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false
  lifecycle {
    ignore_changes = all
  }
}

resource "cloudflare_dns_record" "internal_lb_dns" {
  for_each = local.dns_hostnames_to_create
  zone_id  = coalesce(each.value.zone_id, var.cloudflare_zone_id)
  name     = each.value.domain_name
  content  = local.int_static_address
  type     = "A"
  ttl      = 60
  proxied  = false
}
