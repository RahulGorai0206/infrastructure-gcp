host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

address_name            = "prod-eu-gcp-rahul-status-board-ext-lb-static-ip"
url_map_name            = "prod-eu-gcp-rahul-status-board-ext-lb"
path_matcher_name       = "prod-eu-gcp-rahul-status-board-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-gcp-rahul-status-board-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-gcp-rahul-status-board-ext-lb-forwarding-rule"

certificate_name = "prod-eu-gcp-rahul-status-board-cert"

managed_certificates = {
  "prod-eu-gcp-rahul-status-board-cert-pre-dns-cutover" = {
    domain_name              = "boards.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-eu-gcp-rahul-status-board-cert" = {
    domain_name              = "boards.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}
backend_services    = {}
default_service_key = null

default_bucket_key = "gcp-rahul-status-board"

backend_buckets = {
  "gcp-rahul-status-board" = {
    bucket_name     = "prod-eu-gcp-rahul-status-board-eu-west3"
    gcs_bucket_name = "gcp-rahul-status-board-production-eu-west3"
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
