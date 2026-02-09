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

data "google_secret_manager_secret_version" "cloudflare_api_token" {
  secret  = var.cloudflare_api_token_secret_name
  project = var.service_project_id
}

provider "cloudflare" {
  api_token = data.google_secret_manager_secret_version.cloudflare_api_token.secret_data
}

resource "google_compute_global_address" "default" {
  project = var.host_project_id
  name    = var.address_name
}

locals {
  # Determine the name for the certificate map. For backward compatibility, if the new
  # `certificate_map_name` variable isn't provided, we derive it from the old `certificate_name` variable.
  effective_cert_map_name = var.certificate_map_name != null ? var.certificate_map_name : (var.certificate_name != null ? "${var.certificate_name}-map" : null)

  # Create a lookup map to find the correct zone_id for a given domain in multi-cert mode.
  domain_to_zone_id_map = { for k, v in var.managed_certificates : v.domain_name => v.zone_id }
}


// --- Certificate Creation Logic ---
// The following resources are now created independently, allowing for a graceful migration.

// --- MODE 1: Single-Certificate (Original Functionality) ---
// These resources are created if `var.certificate_name` is not null.
resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = var.certificate_name != null ? toset(var.domains) : toset([])
  project     = var.host_project_id
  name        = coalesce(lookup(var.dns_authorization_names, each.key, null), "dns-auth-${replace(each.key, ".", "-")}")
  location    = var.certificate_location
  description = "DNS Authorization for ${each.value}"
  domain      = each.value
  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_dns_record" "certificate_validation" {
  for_each = { for k, v in google_certificate_manager_dns_authorization.dns_auth : k => v if var.certificate_name != null }

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false
  lifecycle {
    ignore_changes = all
  }
}

resource "google_certificate_manager_certificate" "managed_cert" {
  count       = var.certificate_name != null ? 1 : 0
  project     = var.host_project_id
  name        = var.certificate_name
  location    = var.certificate_location
  description = var.certificate_description

  managed {
    domains = var.domains
    dns_authorizations = [
      for auth in google_certificate_manager_dns_authorization.dns_auth : auth.id
    ]
  }
  lifecycle {
    prevent_destroy = true
  }
  depends_on = [google_certificate_manager_dns_authorization.dns_auth]
}


// --- MODE 2: Multi-Certificate (Net-New Functionality) ---
// These resources are created if `var.managed_certificates` is provided.

resource "google_certificate_manager_dns_authorization" "multi_cert_auth" {
  for_each = var.managed_certificates

  project     = var.host_project_id
  name        = coalesce(each.value.dns_authorization_name, "dns-auth-${replace(each.value.domain_name, ".", "-")}")
  location    = var.certificate_location
  description = each.value.description
  domain      = each.value.domain_name
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [project]
  }
}

resource "cloudflare_dns_record" "multi_cert_validation" {
  for_each = google_certificate_manager_dns_authorization.multi_cert_auth

  zone_id = local.domain_to_zone_id_map[each.value.domain]
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false
  lifecycle {
    ignore_changes = all
  }
}

resource "google_certificate_manager_certificate" "multi_cert" {
  for_each = var.managed_certificates

  project     = var.host_project_id
  name        = each.key
  location    = var.certificate_location
  description = each.value.description
  managed {
    domains            = [each.value.domain_name]
    dns_authorizations = [google_certificate_manager_dns_authorization.multi_cert_auth[each.key].id]
  }
  lifecycle {
    prevent_destroy = true
  }
  depends_on = [google_certificate_manager_dns_authorization.multi_cert_auth]
}

// --- Certificate Map and Entries (Unified) ---
// A single certificate map is created in both modes. Its name is conditional for backward compatibility.
resource "google_certificate_manager_certificate_map" "cert_map" {
  count       = local.effective_cert_map_name != null ? 1 : 0
  project     = var.host_project_id
  name        = local.effective_cert_map_name
  description = "Certificate map for the load balancer"
}

// Map entries for the single certificate
resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  count = var.certificate_name != null && length(var.domains) > 0 ? 1 : 0

  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map[0].name
  name         = "${var.certificate_name}-map-entry"
  description  = "Default entry for the certificate map"
  hostname     = var.domains[0]
  certificates = [google_certificate_manager_certificate.managed_cert[0].id]
  depends_on   = [google_certificate_manager_certificate.managed_cert]
}

// Map entries for the multiple certificates
resource "google_certificate_manager_certificate_map_entry" "multi_cert_entries" {
  for_each = var.managed_certificates

  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map[0].name
  name         = "${each.key}-map-entry"
  description  = "Entry for ${each.value.domain_name}"
  hostname     = each.value.domain_name
  certificates = [google_certificate_manager_certificate.multi_cert[each.key].id]
  depends_on   = [google_certificate_manager_certificate.multi_cert]
}

// --- Load Balancer Backend and Routing Configuration ---
// This section is unchanged and works for both modes.

resource "google_compute_backend_bucket" "buckets" {
  project     = var.service_project_id
  for_each    = var.backend_buckets
  name        = each.value.bucket_name
  description = each.value.description
  bucket_name = each.value.gcs_bucket_name
  enable_cdn  = true

  lifecycle {
    prevent_destroy = true
  }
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
  dynamic "log_config" {
    for_each = each.value.log_config != null ? [each.value.log_config] : []
    content {
      enable      = log_config.value.enable
      sample_rate = log_config.value.sample_rate
    }
  }
  lifecycle {
    prevent_destroy = true
  }
}

locals {
  all_routes = concat(
    flatten([
      for service_key, service_config in var.backend_services : [
        for route in service_config.route_rules : {
          type     = "service"
          key      = service_key
          priority = route.priority
          paths    = route.paths
        }
      ]
    ]),
    flatten([
      for bucket_key, bucket_config in var.backend_buckets : [
        for route in bucket_config.route_rules : {
          type     = "bucket"
          key      = bucket_key
          priority = route.priority
          paths    = route.paths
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

resource "google_compute_url_map" "default" {
  project         = var.host_project_id
  name            = var.url_map_name
  default_service = resource.google_compute_backend_service.services[var.default_service_key].id

  host_rule {
    hosts        = length(var.host_rule_domains) > 0 ? var.host_rule_domains : var.domains
    path_matcher = var.path_matcher_name
  }

  path_matcher {
    name            = var.path_matcher_name
    default_service = resource.google_compute_backend_service.services[var.default_service_key].id

    dynamic "route_rules" {
      for_each = local.sorted_routes
      content {
        priority = route_rules.value.priority
        service  = route_rules.value.type == "service" ? resource.google_compute_backend_service.services[route_rules.value.key].id : resource.google_compute_backend_bucket.buckets[route_rules.value.key].id

        dynamic "match_rules" {
          for_each = route_rules.value.paths
          content {
            path_template_match = match_rules.value
          }
        }
      }
    }
  }
  lifecycle {
    prevent_destroy = true
  }
}

resource "google_compute_target_https_proxy" "default" {
  project         = var.host_project_id
  name            = var.target_https_proxy_name
  url_map         = google_compute_url_map.default.id
  certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.cert_map[0].id}"

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_global_forwarding_rule" "default" {
  project               = var.host_project_id
  name                  = var.forwarding_rule_name
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  target                = google_compute_target_https_proxy.default.id
  ip_address            = google_compute_global_address.default.id
  lifecycle {
    prevent_destroy = true
  }
}

// --- Final DNS Configuration ---
// Creates A records in Cloudflare pointing the domains to the load balancer's IP.
resource "cloudflare_dns_record" "load_balancer" {
  for_each = toset(var.dns_a_record_domains != null ? var.dns_a_record_domains : (length(var.host_rule_domains) > 0 ? var.host_rule_domains : var.domains))

  zone_id = lookup(local.domain_to_zone_id_map, each.value, var.cloudflare_zone_id)
  name    = each.value
  content = google_compute_global_address.default.address
  type    = "A"
  ttl     = 1
  proxied = true
}
