host_project_id                  = "rahul-management"
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Domain configuration
domains = ["chat.rahuldev.co"]

# Hostname to bucket mapping
hostname_bucket_map = {
  "chat.rahuldev.co" = {
    gcs_bucket_name         = "gcp-rahul-agent-chat-bucket-staging"
    backend_bucket_name     = "dev-agent-chat-backend-bucket"
    description             = "Backend bucket for Rahul AI Agent Chat UI"
    custom_response_headers = null # Use defaults
  }
}

# Resource naming
address_name            = "dev-agent-chat-ext-lb-ip"
certificate_name        = "dev-agent-chat-cert"
url_map_name            = "dev-agent-chat-ext-lb"
target_https_proxy_name = "dev-agent-chat-https-proxy"
forwarding_rule_name    = "dev-agent-chat-forwarding-rule"

# Certificate location
certificate_location = "global"

# HTTP to HTTPS redirect
enable_http_redirect = true

# Security headers (use defaults)
default_custom_response_headers = [
  "X-Frame-Options: DENY",
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
