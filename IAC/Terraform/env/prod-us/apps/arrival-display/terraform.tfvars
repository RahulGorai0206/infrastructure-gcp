host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

address_name            = "prod-us-gcp-rahul-arrival-display-ext-lb-static-ip"
url_map_name            = "prod-us-gcp-rahul-arrival-display-ext-lb"
path_matcher_name       = "prod-us-gcp-rahul-arrival-display-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-gcp-rahul-arrival-display-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-gcp-rahul-arrival-display-ext-lb-forwarding-rule"

certificate_name = "prod-us-gcp-rahul-arrival-display-cert"

managed_certificates = {
  "prod-us-gcp-rahul-arrival-display-cert-pre-dns-cutover" = {
    domain_name              = "arrivals.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-us-gcp-rahul-arrival-display-cert" = {
    domain_name              = "arrivals.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}
backend_services    = {}
default_service_key = null

default_bucket_key = "gcp-rahul-arrival-display"

backend_buckets = {
  "gcp-rahul-arrival-display" = {
    bucket_name     = "prod-us-gcp-rahul-arrival-display-us-east4"
    gcs_bucket_name = "gcp-rahul-arrival-display-production-us"
    description     = "Frontend for gcp-rahul-arrival-display"
    route_rules     = []
  },
}
default_custom_response_headers = [
  "X-Frame-Options: DENY",
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
