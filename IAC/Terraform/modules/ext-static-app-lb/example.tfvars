# Example configuration for dev environment
# Location: IAC/Terraform/env/dev/apps/static-apps/terraform.tfvars

host_project_id    = "rahul-management"
service_project_id = "rbn-development"

# Cloudflare configuration
cloudflare_zone_id               = "blank"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"

# All domains that need SSL certificates
domains = [
  "app1.rahuldev.co",
  "app2.rahuldev.co",
  "docs.rahuldev.co"
]

# Map each hostname to its GCS bucket
hostname_bucket_map = {
  "app1.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul-app1-static-dev"
    backend_bucket_name = "dev-app1-backend-bucket"
    description         = "App 1 Static Assets"
  }

  "app2.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul-app2-static-dev"
    backend_bucket_name = "dev-app2-backend-bucket"
    description         = "App 2 Static Assets"
    # Custom CDN policy with longer cache times
    cdn_policy = {
      cache_mode       = "CACHE_ALL_STATIC"
      client_ttl       = 7200
      default_ttl      = 7200
      max_ttl          = 172800
      negative_caching = true
    }
  }

  "docs.rahuldev.co" = {
    gcs_bucket_name     = "gcp-rahul-docs-static-dev"
    backend_bucket_name = "dev-docs-backend-bucket"
    description         = "Documentation Site"
    compression_mode    = "AUTOMATIC"
    # Override security headers for docs
    custom_response_headers = [
      "X-Frame-Options: SAMEORIGIN",
      "X-Content-Type-Options: nosniff",
      "Content-Security-Policy: default-src 'self'; style-src 'self' 'unsafe-inline'",
    ]
  }
}

# Resource naming (use consistent prefixes per environment)
address_name            = "dev-static-apps-ext-lb-ip"
certificate_name        = "dev-static-apps-cert"
url_map_name            = "dev-static-apps-ext-lb"
target_https_proxy_name = "dev-static-apps-https-proxy"
forwarding_rule_name    = "dev-static-apps-forwarding-rule"

# Certificate configuration
certificate_location    = "global"
certificate_description = "Google-managed certificate for dev static apps"

# Enable HTTP to HTTPS redirect
enable_http_redirect = true

# Bucket IAM configuration
# enable_public_access = false  # Default: Backend buckets access private buckets directly
# enable_public_access = true   # Only if you need public access (requires org policy approval)

# NOTE: CORS must be configured where buckets are created (in the bucket resource),
# not in this load balancer module. See README for details.

# Optionally override default security headers
# default_custom_response_headers = [
#   "X-Frame-Options: DENY",
#   "X-Content-Type-Options: nosniff",
#   "X-XSS-Protection: 1; mode=block",
#   "Referrer-Policy: strict-origin-when-cross-origin",
#   "Permissions-Policy: geolocation=(), microphone=(), camera=()"
# ]

