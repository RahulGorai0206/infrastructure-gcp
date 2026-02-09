# Global IP address for the load balancer
resource "google_compute_global_address" "default" {
  project = var.host_project_id
  name    = var.address_name
}

# DNS Authorization for SSL certificate validation
resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = toset(var.domains)
  project     = var.host_project_id
  name        = "dns-auth-${substr(replace(each.key, ".", "-"), 0, 53)}"
  location    = var.certificate_location
  description = "DNS Authorization for ${each.value}"
  domain      = each.value
  lifecycle {
    prevent_destroy = false
  }
}

# Cloudflare DNS records for certificate validation
resource "cloudflare_dns_record" "certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.dns_auth

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false
}

# Managed SSL certificate
resource "google_certificate_manager_certificate" "managed_cert" {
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
    prevent_destroy = false
  }
  depends_on = [google_certificate_manager_dns_authorization.dns_auth]
}

# Certificate map for the load balancer
resource "google_certificate_manager_certificate_map" "cert_map" {
  project     = var.host_project_id
  name        = substr("${var.certificate_name}-map", 0, 63)
  description = "Certificate map for the load balancer"
}

# Certificate map entries for each domain
resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  for_each     = toset(var.domains)
  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map.name
  name         = "entry-${substr(replace(each.key, ".", "-"), 0, 57)}"
  description  = "Certificate map entry for ${each.value}"
  hostname     = each.value
  certificates = [google_certificate_manager_certificate.managed_cert.id]
  depends_on   = [google_certificate_manager_certificate.managed_cert]
}

# Service account for each bucket (for HMAC authentication)
resource "google_service_account" "bucket_service_accounts" {
  for_each     = var.hostname_bucket_map
  project      = var.service_project_id
  account_id   = each.value.service_account_id != null ? each.value.service_account_id : substr("cdn-${replace(each.key, ".", "-")}", 0, 30)
  display_name = "CDN Service Account for ${each.key}"
}

# Grant storage object viewer access to service accounts (includes get and list permissions)
resource "google_storage_bucket_iam_member" "bucket_object_viewer" {
  for_each = var.hostname_bucket_map
  bucket   = each.value.gcs_bucket_name
  role     = "roles/storage.objectViewer"
  member   = "serviceAccount:${google_service_account.bucket_service_accounts[each.key].email}"
}

# Grant storage legacy object reader for backward compatibility
resource "google_storage_bucket_iam_member" "bucket_legacy_reader" {
  for_each = var.hostname_bucket_map
  bucket   = each.value.gcs_bucket_name
  role     = "roles/storage.legacyObjectReader"
  member   = "serviceAccount:${google_service_account.bucket_service_accounts[each.key].email}"
}

# Create HMAC keys for service accounts
# Note: This requires the org policy constraint 'constraints/iam.disableServiceAccountKeyCreation' to be disabled
# If this is not possible, you'll need to create HMAC keys manually or use a different authentication method
resource "google_storage_hmac_key" "bucket_hmac_keys" {
  for_each              = var.hostname_bucket_map
  project               = var.service_project_id
  service_account_email = google_service_account.bucket_service_accounts[each.key].email

  lifecycle {
    # Prevent accidental key recreation which could break existing configurations
    create_before_destroy = true
  }
}

# Network endpoint groups (pointing to storage.googleapis.com)
resource "google_compute_global_network_endpoint_group" "storage_negs" {
  for_each              = var.hostname_bucket_map
  project               = var.service_project_id
  name                  = each.value.neg_name != null ? each.value.neg_name : "neg-${replace(each.key, ".", "-")}"
  network_endpoint_type = "INTERNET_FQDN_PORT"
  default_port          = 443
}

# Network endpoints (actual FQDN to storage API)
resource "google_compute_global_network_endpoint" "storage_endpoints" {
  for_each                      = var.hostname_bucket_map
  project                       = var.service_project_id
  global_network_endpoint_group = google_compute_global_network_endpoint_group.storage_negs[each.key].id
  fqdn                          = "${each.value.gcs_bucket_name}.storage.googleapis.com"
  port                          = google_compute_global_network_endpoint_group.storage_negs[each.key].default_port
}

# Backend services (with HMAC authentication)
resource "google_compute_backend_service" "backends" {
  for_each              = var.hostname_bucket_map
  project               = var.service_project_id
  name                  = each.value.backend_service_name != null ? each.value.backend_service_name : "backend-service-${replace(each.key, ".", "-")}"
  description           = each.value.description
  load_balancing_scheme = "EXTERNAL_MANAGED"
  compression_mode      = each.value.compression_mode
  protocol              = "HTTPS"
  enable_cdn            = true

  backend {
    group = google_compute_global_network_endpoint_group.storage_negs[each.key].id
  }

  custom_request_headers = concat(
    [
      "Host:${each.value.gcs_bucket_name}.storage.googleapis.com",
      "Cookie:", # Unset cookies to avoid HMAC authentication failure
    ],
    each.value.custom_request_headers != null ? each.value.custom_request_headers : []
  )

  custom_response_headers = concat(
    each.value.custom_response_headers != null ? each.value.custom_response_headers : var.default_custom_response_headers,
    ["X-Cache-Hit:{cdn_cache_status}"]
  )

  cdn_policy {
    cache_mode = each.value.cdn_policy.cache_mode
    # TTL settings: only valid with CACHE_ALL_STATIC mode
    # With FORCE_CACHE_ALL, these must be null
    client_ttl                   = each.value.cdn_policy.cache_mode == "CACHE_ALL_STATIC" ? each.value.cdn_policy.client_ttl : null
    default_ttl                  = each.value.cdn_policy.cache_mode == "CACHE_ALL_STATIC" ? each.value.cdn_policy.default_ttl : null
    max_ttl                      = each.value.cdn_policy.cache_mode == "CACHE_ALL_STATIC" ? each.value.cdn_policy.max_ttl : null
    negative_caching             = each.value.cdn_policy.negative_caching
    serve_while_stale            = each.value.cdn_policy.serve_while_stale
    signed_url_cache_max_age_sec = each.value.cdn_policy.signed_url_cache_max_age_sec

    cache_key_policy {
      include_host         = true
      include_query_string = true
    }

    # Optional: Allow bypassing cache with header
    bypass_cache_on_request_headers {
      header_name = "X-Bypass-Cache"
    }
  }

  # HMAC authentication for private bucket access
  security_settings {
    aws_v4_authentication {
      access_key_id = google_storage_hmac_key.bucket_hmac_keys[each.key].access_id
      access_key    = google_storage_hmac_key.bucket_hmac_keys[each.key].secret
      origin_region = var.dummy_aws_region # Dummy region required by API
    }
  }

  lifecycle {
    prevent_destroy = false
  }
}

locals {
  # Get first hostname as default for URL map
  default_hostname = keys(var.hostname_bucket_map)[0]
}

# URL map with hostname-based routing
resource "google_compute_url_map" "default" {
  project         = var.host_project_id
  name            = var.url_map_name
  description     = "URL map for static app load balancer with hostname-based routing (private bucket access)"
  default_service = google_compute_backend_service.backends[local.default_hostname].id

  # Create one host rule per hostname
  dynamic "host_rule" {
    for_each = var.hostname_bucket_map
    content {
      hosts        = [host_rule.key]
      path_matcher = "matcher-${replace(host_rule.key, ".", "-")}"
    }
  }

  # Create one path matcher per hostname with SPA routing support
  dynamic "path_matcher" {
    for_each = var.hostname_bucket_map
    content {
      name            = "matcher-${replace(path_matcher.key, ".", "-")}"
      default_service = google_compute_backend_service.backends[path_matcher.key].id

      # Default route action - rewrite all non-matching paths to index.html
      default_route_action {
        url_rewrite {
          path_prefix_rewrite = "/index.html"
        }
      }

      # Static asset paths - serve directly from GCS (takes precedence over default)
      dynamic "path_rule" {
        for_each = length(path_matcher.value.static_asset_paths) > 0 ? [1] : []
        content {
          paths   = path_matcher.value.static_asset_paths
          service = google_compute_backend_service.backends[path_matcher.key].id
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = false
  }
}

# HTTP to HTTPS redirect URL map
resource "google_compute_url_map" "http_redirect" {
  count   = var.enable_http_redirect ? 1 : 0
  project = var.host_project_id
  name    = "${var.url_map_name}-http-redirect"

  default_url_redirect {
    https_redirect         = true
    strip_query            = false
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
  }
}

# HTTP proxy for redirect
resource "google_compute_target_http_proxy" "http_redirect" {
  count   = var.enable_http_redirect ? 1 : 0
  project = var.host_project_id
  name    = "${var.target_https_proxy_name}-http"
  url_map = google_compute_url_map.http_redirect[0].id
}

# HTTP forwarding rule (port 80)
resource "google_compute_global_forwarding_rule" "http_redirect" {
  count                 = var.enable_http_redirect ? 1 : 0
  project               = var.host_project_id
  name                  = "${var.forwarding_rule_name}-http"
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "80"
  target                = google_compute_target_http_proxy.http_redirect[0].id
  ip_address            = google_compute_global_address.default.id

  lifecycle {
    prevent_destroy = false
  }
}

# HTTPS proxy
resource "google_compute_target_https_proxy" "default" {
  project         = var.host_project_id
  name            = var.target_https_proxy_name
  url_map         = google_compute_url_map.default.id
  certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.cert_map.id}"

  lifecycle {
    create_before_destroy = true
  }
}

# HTTPS forwarding rule (port 443)
resource "google_compute_global_forwarding_rule" "default" {
  project               = var.host_project_id
  name                  = var.forwarding_rule_name
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  target                = google_compute_target_https_proxy.default.id
  ip_address            = google_compute_global_address.default.id

  lifecycle {
    prevent_destroy = false
  }
}

# Cloudflare DNS records for load balancer
resource "cloudflare_dns_record" "load_balancer" {
  for_each = toset(var.domains)

  zone_id = var.cloudflare_zone_id
  name    = each.value
  content = google_compute_global_address.default.address
  type    = "A"
  ttl     = 60
  proxied = true
}
