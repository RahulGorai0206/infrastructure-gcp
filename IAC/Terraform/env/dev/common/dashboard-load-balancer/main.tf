module "dashboard_load_balancer" {
  source = "../../../../modules/dashboard-ext-app-load-balancer"

  host_project_id                  = var.host_project_id
  service_project_id               = var.service_project_id
  cloudflare_zone_id               = var.cloudflare_zone_id
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name
  domains                          = var.domains
  host_rule_domains                = var.host_rule_domains
  managed_certificates             = var.managed_certificates
  default_service_key              = var.default_service_key

  address_name            = var.address_name
  certificate_name        = var.certificate_name
  url_map_name            = var.url_map_name
  path_matcher_name       = var.path_matcher_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name
  dns_authorization_names = var.dns_authorization_names

  backend_buckets  = var.backend_buckets
  backend_services = var.backend_services
}