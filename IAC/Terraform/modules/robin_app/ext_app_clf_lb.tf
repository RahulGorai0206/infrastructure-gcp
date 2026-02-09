module "shared_vpc_prod_ext_lb" {
  source = "../ext-app-load-balancer"

  count                            = var.enable_ext_clf_cert_lb ? 1 : 0
  host_project_id                  = var.host_project_id
  service_project_id               = local.current_env.service_project_id
  cloudflare_zone_id               = local.current_env.cloudflare_zone_id
  cloudflare_api_token_secret_name = local.current_env.cloudflare_api_token_secret_name

  managed_certificates = var.managed_certificates
  certificate_name     = var.certificate_name

  default_service_key     = var.default_backend_key
  address_name            = var.address_name
  url_map_name            = var.ext_lb_name
  path_matcher_name       = var.path_matcher_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name

  backend_buckets  = var.backend_buckets
  backend_services = var.production_backend_services
  depends_on       = [module.cr_negs]
}
