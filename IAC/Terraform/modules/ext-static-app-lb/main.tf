resource "google_compute_global_address" "default" {
  project = var.host_project_id
  name    = var.address_name
}

resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = toset(var.domains)
  project     = var.host_project_id
  name        = "${var.certificate_name}-dns-auth-${replace(each.key, ".", "-")}"
  location    = var.certificate_location
  description = "DNS Authorization for ${each.value}"
  domain      = each.value
  lifecycle {
    # TODO: Change to true before production deployment
    prevent_destroy = false
  }
}

resource "cloudflare_dns_record" "certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.dns_auth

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

# All lifecycle changes are allowed for now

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
    create_before_destroy = true
    # TODO: Change to true before production deployment
    prevent_destroy = false
  }
  depends_on = [google_certificate_manager_dns_authorization.dns_auth]
}

resource "google_certificate_manager_certificate_map" "cert_map" {
  project     = var.host_project_id
  name        = "${var.certificate_name}-map"
  description = "Certificate map for the load balancer"

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  for_each     = toset(var.domains)
  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map.name
  name         = "${var.certificate_name}-entry-${replace(each.key, ".", "-")}"
  description  = "Certificate map entry for ${each.value}"
  hostname     = each.value
  certificates = [google_certificate_manager_certificate.managed_cert.id]

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [google_certificate_manager_certificate.managed_cert]
}

resource "google_compute_backend_bucket" "buckets" {
  for_each                = var.hostname_bucket_map
  project                 = var.service_project_id
  name                    = each.value.backend_bucket_name != null ? each.value.backend_bucket_name : "backend-${replace(each.key, ".", "-")}"
  description             = each.value.description
  bucket_name             = each.value.gcs_bucket_name
  enable_cdn              = false
  custom_response_headers = each.value.custom_response_headers != null ? each.value.custom_response_headers : var.default_custom_response_headers

  # Google Cloud CDN disabled - relying on Cloudflare CDN for caching
  # This prevents index.html from being cached at the GCP layer while
  # Cloudflare still caches static assets (.js, .css, images) by default
  #
  # NOTE: Query string stripping is handled in Cloudflare URL rewrite rules
  # This allows SPAs to use query params for client-side routing (e.g., ?location=1234)
  # while preventing GCS "Unsupported query parameter" errors
  # See cloudflare-url-rewrites/cloudflare.tf for configuration details

  lifecycle {
    # TODO: Change to true before production deployment
    prevent_destroy = false
  }
}

# Grant public read access to each bucket
# Note: This requires the org policy 'constraints/storage.publicAccessPrevention'
# to allow public access at the project or bucket level
resource "google_storage_bucket_iam_member" "public_read" {
  for_each = var.enable_public_access ? var.hostname_bucket_map : {}
  bucket   = each.value.gcs_bucket_name
  role     = "roles/storage.objectViewer"
  member   = "allUsers"
}

# Note: Website configuration (index.html as main page and 404 page) should be set
# directly on the google_storage_bucket resource where the bucket is created.
# This enables SPA routing by serving index.html for:
# - Directory requests (e.g., / → /index.html)
# - Missing files (e.g., /dashboard → /index.html, then React Router handles the route)

locals {
  # Get first hostname as default for URL map
  is_map_not_empty = length(var.hostname_bucket_map) > 0
  default_hostname = local.is_map_not_empty ? keys(var.hostname_bucket_map)[0] : null
}

resource "google_compute_url_map" "default" {
  count           = local.is_map_not_empty ? 1 : 0
  project         = var.host_project_id
  name            = var.url_map_name
  description     = "URL map for static app load balancer with hostname-based routing"
  default_service = google_compute_backend_bucket.buckets[local.default_hostname].id

  # Create one host rule per hostname
  dynamic "host_rule" {
    for_each = var.hostname_bucket_map
    content {
      hosts        = [host_rule.key]
      path_matcher = "matcher-${replace(host_rule.key, ".", "-")}"
    }
  }

  # Create one path matcher per hostname (wildcard all paths to the bucket)
  dynamic "path_matcher" {
    for_each = var.hostname_bucket_map
    content {
      name            = "matcher-${replace(path_matcher.key, ".", "-")}"
      default_service = google_compute_backend_bucket.buckets[path_matcher.key].id

      # Wildcard: all paths go to the same bucket
      path_rule {
        paths   = ["/**"]
        service = google_compute_backend_bucket.buckets[path_matcher.key].id
      }
    }
  }

  lifecycle {
    # TODO: Change to true before production deployment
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
    # TODO: Change to true before production deployment
    prevent_destroy = false
  }
}

# HTTPS proxy
resource "google_compute_target_https_proxy" "default" {
  count           = local.is_map_not_empty ? 1 : 0
  project         = var.host_project_id
  name            = var.target_https_proxy_name
  url_map         = google_compute_url_map.default[0].id
  certificate_map = "//certificatemanager.googleapis.com/${google_certificate_manager_certificate_map.cert_map.id}"

  lifecycle {
    create_before_destroy = true
  }
}

# HTTPS forwarding rule (port 443)
resource "google_compute_global_forwarding_rule" "default" {
  count                 = local.is_map_not_empty ? 1 : 0
  project               = var.host_project_id
  name                  = var.forwarding_rule_name
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  target                = google_compute_target_https_proxy.default[0].id
  ip_address            = google_compute_global_address.default.id

  lifecycle {
    # TODO: Change to true before production deployment
    prevent_destroy = false
  }
}

resource "cloudflare_dns_record" "load_balancer" {
  for_each = toset(var.domains)

  zone_id = var.cloudflare_zone_id
  name    = each.value
  content = google_compute_global_address.default.address
  type    = "A"
  ttl     = 1
  proxied = true
}
