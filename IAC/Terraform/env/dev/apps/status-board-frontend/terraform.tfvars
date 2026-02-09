# Project IDs
host_project_id    = "rahul-management"
service_project_id = "rbn-development"

# Hostnames and their GCS bucket configurations
hostname_bucket_map = {
  "boards.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul-status-board-dev"
    backend_bucket_name = "dev-rahul-status-board-backend-bucket"
    description         = "Frontends for status boards"
  }
}

# All domains that need SSL certificates
domains = [
  "boards.rahuldev.co"
]

# Load balancer resource names
address_name = "dev-status-board-ext-lb-ip"
# NOTE: To update domains, create a new cert by appending a version suffix (e.g., -v2, -v3)
# Otherwise we'll run into an issue with downtime.
certificate_name        = "dev-status-board-cert"
url_map_name            = "dev-status-board-ext-lb"
target_https_proxy_name = "dev-status-board-https-proxy"
forwarding_rule_name    = "dev-status-board-forwarding-rule"

# Cloudflare configuration
cloudflare_zone_id               = "blank"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
certificate_location             = "global"

# HTTP to HTTPS redirect
enable_http_redirect = true

# Default security headers (using module defaults)
default_custom_response_headers = [
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
