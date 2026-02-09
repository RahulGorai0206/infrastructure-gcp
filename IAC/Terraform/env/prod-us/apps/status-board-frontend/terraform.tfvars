host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

address_name            = "prod-us-gcp-rahul-status-board-ext-lb-static-ip"
url_map_name            = "prod-us-gcp-rahul-status-board-ext-lb"
path_matcher_name       = "prod-us-gcp-rahul-status-board-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-gcp-rahul-status-board-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-gcp-rahul-status-board-ext-lb-forwarding-rule"

certificate_name = "prod-us-gcp-rahul-status-board-cert"

managed_certificates = {
  "prod-us-gcp-rahul-status-board-cert-pre-dns-cutover" = {
    domain_name              = "boards.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },

  "prod-us-gcp-rahul-status-board-cert" = {
    domain_name              = "boards.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}
backend_services    = {}
default_service_key = null

default_bucket_key = "gcp-rahul-status-board"

backend_buckets = {
  "gcp-rahul-status-board" = {
    bucket_name     = "prod-us-gcp-rahul-status-board-us-east4"
    gcs_bucket_name = "gcp-rahul-status-board-production-us-east4"
    description     = "Frontend for gcp-rahul-status-board"
    route_rules = [
      {
        priority = 1
        paths    = ["/**"]
        url_rewrite = {
          path_prefix_rewrite = "/master/"
        }
      }
    ]
  },
}
default_custom_response_headers = [
  "X-Content-Type-Options: nosniff",
  "X-XSS-Protection: 1; mode=block",
  "Referrer-Policy: strict-origin-when-cross-origin"
]
