module "static_site_lb" {
  source = "../../../../modules/ext-app-load-balancer-weighted-backend"

  host_project_id                  = var.host_project_id
  service_project_id               = var.service_project_id
  cloudflare_zone_id               = var.cloudflare_zone_id
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name
  enable_http                      = var.enable_http
  default_custom_response_headers  = var.default_custom_response_headers
  managed_certificates             = var.managed_certificates
  certificate_name                 = var.certificate_name

  default_service_key = var.default_service_key
  default_bucket_key  = var.default_bucket_key

  address_name            = var.address_name
  url_map_name            = var.url_map_name
  path_matcher_name       = var.path_matcher_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name

  backend_buckets  = var.backend_buckets
  backend_services = var.backend_services
}
