# Project IDs
host_project_id    = "rahul-management"
service_project_id = "rbn-development"

# Hostnames and their GCS bucket configurations
hostname_bucket_map = {
  "static.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul"
    backend_bucket_name = "dev-gcp-rahul-backend-bucket"
    description         = "gcp-rahul bucket frontend & dns"
  }
}

# All domains that need SSL certificates
domains = [
  "static.rahuldev.co"
]

# Load balancer resource names
address_name = "dev-gcp-rahul-ext-lb-ip"
# NOTE: To update domains, create a new cert by appending a version suffix (e.g., -v2, -v3)
# Otherwise we'll run into an issue with downtime.
certificate_name        = "dev-gcp-rahul-cert"
url_map_name            = "dev-gcp-rahul-static-ext-lb"
target_https_proxy_name = "dev-gcp-rahul-https-proxy"
forwarding_rule_name    = "dev-gcp-rahul-forwarding-rule"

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
