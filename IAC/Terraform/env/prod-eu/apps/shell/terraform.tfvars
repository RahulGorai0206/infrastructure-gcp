# Project IDs
host_project_id    = "rahul-management"
service_project_id = "rahul-production-eu"

# Hostnames and their GCS bucket configurations
hostname_bucket_map = {
  "shell.rahul.eu" = {
    gcs_bucket_name     = "gcp-dashboard-shell-bucket-production-eu-west3"
    backend_bucket_name = "prod-eu-dashboard-shell-backend-bucket"
    description         = "The rahul dashboard shell application"
  }
}

# All domains that need SSL certificates
domains = [
  "shell.rahul.eu"
]

# Load balancer resource names
address_name            = "prod-eu-dashboard-shell-ext-lb-ip"
certificate_name        = "prod-eu-dashboard-shell-cert"
url_map_name            = "prod-eu-dashboard-shell-ext-lb"
target_https_proxy_name = "prod-eu-dashboard-shell-https-proxy"
forwarding_rule_name    = "prod-eu-dashboard-shell-forwarding-rule"

# Cloudflare configuration
cloudflare_zone_id               = "blank" # rahul.eu
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
certificate_location             = "global"

# HTTP to HTTPS redirect
enable_http_redirect = true

# Default security headers
default_custom_response_headers = [
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]

