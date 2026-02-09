host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

address_name            = "prod-us-gcp-rahul-guest-ui-ext-lb-static-ip"
url_map_name            = "prod-us-gcp-rahul-guest-ui-ext-lb"
path_matcher_name       = "prod-us-gcp-rahul-guest-ui-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-gcp-rahul-guest-ui-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-gcp-rahul-guest-ui-ext-lb-forwarding-rule"

certificate_name = "prod-us-gcp-rahul-guest-ui-cert"

managed_certificates = {
  "prod-us-gcp-rahul-guest-ui-cert-pre-dns-cutover" = {
    domain_name              = "guest.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-us-gcp-rahul-guest-ui-cert" = {
    domain_name              = "guest.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}
backend_services    = {}
default_service_key = null

default_bucket_key = "gcp-rahul-guest-ui"

backend_buckets = {
  "gcp-rahul-guest-ui" = {
    bucket_name     = "prod-us-gcp-rahul-guest-ui-us-east4"
    gcs_bucket_name = "gcp-rahul-guest-ui-production"
    description     = "Frontend for gcp-rahul-guest-ui"
    route_rules     = []
  },
}
default_custom_response_headers = [
  "X-Frame-Options: DENY",
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
