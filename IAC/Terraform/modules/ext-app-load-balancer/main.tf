terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 3.0.0"
    }
  }
}

# data "google_secret_manager_secret_version" "cloudflare_api_token" {
#   secret  = var.cloudflare_api_token_secret_name
#   project = var.service_project_id
# }

# provider "cloudflare" {
#   api_token = data.google_secret_manager_secret_version.cloudflare_api_token.secret_data
# }

locals {
  base_name               = var.prefix != null && var.name != null ? "${var.prefix}-${var.name}" : null
  address_name            = coalesce(var.address_name, local.base_name != null ? "${local.base_name}-ext-lb-static-ip" : null)
  url_map_name            = coalesce(var.url_map_name, local.base_name != null ? "${local.base_name}-ext-lb-url-map" : null)
  path_matcher_name       = coalesce(var.path_matcher_name, local.base_name != null ? "${local.base_name}-ext-lb-path-matcher" : null)
  target_https_proxy_name = coalesce(var.target_https_proxy_name, local.base_name != null ? "${local.base_name}-ext-lb-https-proxy" : null)
  forwarding_rule_name    = coalesce(var.forwarding_rule_name, local.base_name != null ? "${local.base_name}-ext-lb-forwarding-rule" : null)

  cert_base_name = var.certificate_name != null ? var.certificate_name : keys(var.managed_certificates)[0]

  dns_hostnames_to_create = {
    for key, cert in var.managed_certificates : key => cert
    if cert.create_dns_record == true
  }

  validation_records_to_create = {
    for key, cert in var.managed_certificates : key => cert
    if cert.create_validation_record == true
  }

  all_routes = concat(
    flatten([
      for service_key, service_config in var.backend_services : [
        for route in service_config.route_rules : {
          type                  = "service"
          key                   = service_key
          priority              = route.priority
          paths                 = route.paths
          match_mode            = lookup(route, "match_mode", null)
          path_rewrite          = null # Not applicable to services
          path_template_rewrite = null # Not applicable to services
        }
      ]
    ]),
    flatten([
      for bucket_key, bucket_config in var.backend_buckets : [
        for route in bucket_config.route_rules : {
          type                  = "bucket"
          key                   = bucket_key
          priority              = route.priority
          paths                 = route.paths
          match_mode            = lookup(route, "match_mode", null)
          path_rewrite          = lookup(route, "path_rewrite", null)
          path_template_rewrite = lookup(route, "path_template_rewrite", null)
        }
      ]
    ])
  )

  sorted_priorities = distinct(sort([
    for route in local.all_routes : format("%05d", route.priority)
  ]))

  sorted_routes = flatten([
    for priority_str in local.sorted_priorities : [
      for route in local.all_routes : route
      if format("%05d", route.priority) == priority_str
    ]
  ])
}

# data "google_secret_manager_secret_version" "cloudflare_api_token" {
#   secret  = var.cloudflare_api_token_secret_name
#   project = var.service_project_id
#   version = var.cloudflare_api_token_secret_version
# }

# provider "cloudflare" {
#   api_token = data.google_secret_manager_secret_version.cloudflare_api_token.secret_data
# }

resource "google_compute_global_address" "default" {
  project = var.host_project_id
  name    = local.address_name
}

resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = local.validation_records_to_create
  project     = var.host_project_id
  name        = "dns-auth-${replace(each.value.domain_name, ".", "-")}"
  location    = var.certificate_location
  description = "DNS Authorization for ${each.value.domain_name}"
  domain      = each.value.domain_name
}

resource "cloudflare_dns_record" "certificate_validation" {
  for_each = { for key, auth in google_certificate_manager_dns_authorization.dns_auth : key => {
    config = var.managed_certificates[key]
    auth   = auth
  } if var.managed_certificates[key].create_cloudflare_validation_record }
  zone_id = coalesce(each.value.config.zone_id, var.cloudflare_zone_id)
  name    = each.value.auth.dns_resource_record[0].name
  content = each.value.auth.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false
}

resource "google_certificate_manager_certificate" "managed_cert" {
  for_each    = local.validation_records_to_create
  project     = var.host_project_id
  name        = each.key
  location    = var.certificate_location
  description = each.value.description
  managed {
    domains = [each.value.domain_name]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.dns_auth[each.key].id
    ]
  }
}

resource "google_certificate_manager_certificate_map" "cert_map" {
  project     = var.host_project_id
  name        = "${local.cert_base_name}-map"
  description = "Certificate map for the load balancer"
}

resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  for_each     = local.validation_records_to_create
  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map.name
  name         = coalesce(each.value.map_entry_name, "map-entry-${replace(each.value.domain_name, ".", "-")}")
  description  = "Map entry for ${each.value.domain_name}"
  hostname     = each.value.domain_name
  certificates = [google_certificate_manager_certificate.managed_cert[each.key].id]
}

resource "google_compute_backend_bucket" "buckets" {
  project     = var.service_project_id
  for_each    = var.backend_buckets
  name        = each.value.bucket_name
  description = each.value.description
  bucket_name = each.value.gcs_bucket_name
  enable_cdn  = false
  # lifecycle {
  #   prevent_destroy = true
  # }
}

resource "google_compute_backend_service" "services" {
  project                         = var.service_project_id
  for_each                        = var.backend_services
  name                            = each.value.service_name
  protocol                        = "HTTP"
  port_name                       = "http"
  load_balancing_scheme           = "EXTERNAL_MANAGED"
  timeout_sec                     = 30
  connection_draining_timeout_sec = 300
  backend {
    group           = "https://www.googleapis.com/compute/v1/projects/${var.service_project_id}/regions/${each.value.neg_region}/networkEndpointGroups/${each.value.neg_name}"
    balancing_mode  = "UTILIZATION"
    capacity_scaler = 1.0
  }
}

resource "google_compute_url_map" "default" {
  project         = var.host_project_id
  name            = local.url_map_name
  default_service = resource.google_compute_backend_service.services[var.default_service_key].id
  host_rule {
    hosts        = [for cert in var.managed_certificates : cert.domain_name]
    path_matcher = local.path_matcher_name
  }
  path_matcher {
    name            = local.path_matcher_name
    default_service = resource.google_compute_backend_service.services[var.default_service_key].id
    dynamic "route_rules" {
      for_each = local.sorted_routes
      content {
        priority = route_rules.value.priority
        service  = route_rules.value.type == "service" ? resource.google_compute_backend_service.services[route_rules.value.key].id : resource.google_compute_backend_bucket.buckets[route_rules.value.key].id

        dynamic "route_action" {
          for_each = (route_rules.value.path_rewrite != null || route_rules.value.path_template_rewrite != null) ? [1] : []
          content {
            url_rewrite {
              path_prefix_rewrite   = route_rules.value.path_rewrite
              path_template_rewrite = route_rules.value.path_template_rewrite
            }
          }
        }

        dynamic "match_rules" {
          for_each = route_rules.value.paths
          content {
            prefix_match        = (route_rules.value.match_mode == "PREFIX_MATCH" || (route_rules.value.match_mode == null && route_rules.value.path_rewrite != null)) ? match_rules.value : null
            path_template_match = (route_rules.value.match_mode == "PATH_TEMPLATE_MATCH" || (route_rules.value.match_mode == null && route_rules.value.path_rewrite == null)) ? match_rules.value : null
            full_path_match     = route_rules.value.match_mode == "FULL_PATH_MATCH" ? match_rules.value : null
            regex_match         = route_rules.value.match_mode == "REGEX_MATCH" ? match_rules.value : null
          }
        }
      }
    }
  }
  # lifecycle {
  #   prevent_destroy = true
  # }
}

resource "google_compute_target_https_proxy" "default" {
  project         = var.host_project_id
  name            = local.target_https_proxy_name
  url_map         = google_compute_url_map.default.id
  certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.cert_map.id}"
  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_global_forwarding_rule" "default" {
  project               = var.host_project_id
  name                  = local.forwarding_rule_name
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  target                = google_compute_target_https_proxy.default.id
  ip_address            = google_compute_global_address.default.id
  # lifecycle {
  #   prevent_destroy = true
  # }
}

resource "cloudflare_dns_record" "load_balancer" {
  for_each = local.dns_hostnames_to_create
  zone_id  = coalesce(each.value.zone_id, var.cloudflare_zone_id)
  name     = each.value.domain_name
  content  = google_compute_global_address.default.address
  type     = "A"
  ttl      = 1
  proxied  = true
}
