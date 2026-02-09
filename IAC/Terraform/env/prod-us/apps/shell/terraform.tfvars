# Project IDs
host_project_id    = "rahul-management"
service_project_id = "rahul-production-us"

# Hostnames and their GCS bucket configurations
hostname_bucket_map = {
  "shell.rahul.com" = {
    gcs_bucket_name     = "gcp-dashboard-shell-bucket-production"
    backend_bucket_name = "prod-us-dashboard-shell-backend-bucket"
    description         = "The rahul dashboard shell application"
  }
}

# All domains that need SSL certificates
domains = [
  "shell.rahul.com"
]

# Load balancer resource names
address_name            = "prod-us-dashboard-shell-ext-lb-ip"
certificate_name        = "prod-us-dashboard-shell-cert"
url_map_name            = "prod-us-dashboard-shell-ext-lb"
target_https_proxy_name = "prod-us-dashboard-shell-https-proxy"
forwarding_rule_name    = "prod-us-dashboard-shell-forwarding-rule"

# Cloudflare configuration
cloudflare_zone_id               = "blank" # rahul.com
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
certificate_location             = "global"

# HTTP to HTTPS redirect
enable_http_redirect = true

# Default security headers
default_custom_response_headers = [
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]

