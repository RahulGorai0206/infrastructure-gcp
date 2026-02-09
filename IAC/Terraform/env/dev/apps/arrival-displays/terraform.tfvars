# Project IDs
host_project_id    = "rahul-management"
service_project_id = "rbn-development"

# Hostnames and their GCS bucket configurations
hostname_bucket_map = {
  "arrivals.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul-arrival-display-staging"
    backend_bucket_name = "dev-arrival-display-backend-bucket"
    description         = "The rahul visitor arrival display application"
  }
}

# All domains that need SSL certificates
domains = [
  "arrivals.rahuldev.co"
]

# Load balancer resource names
address_name = "dev-arrival-displays-ext-lb-ip"
# NOTE: To update domains, create a new cert by appending a version suffix (e.g., -v2, -v3)
# Otherwise we'll run into an issue with downtime.
certificate_name        = "dev-arrival-displays-cert"
url_map_name            = "dev-arrival-displays-ext-lb"
target_https_proxy_name = "dev-arrival-displays-https-proxy"
forwarding_rule_name    = "dev-arrival-displays-forwarding-rule"

# Cloudflare configuration
cloudflare_zone_id               = "blank"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
certificate_location             = "global"

# HTTP to HTTPS redirect
enable_http_redirect = true

# Default security headers (using module defaults)
default_custom_response_headers = [
  "X-Frame-Options: DENY",
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
