module "internal_lb" {
  source = "../../../../modules/networking/loadbalancer/prod-reg-int-lb"

  host_project_id                  = var.host_project_id
  service_project_id               = var.service_project_id
  name                             = var.int_lb_name
  region                           = var.region
  network_self_link                = var.network_self_link
  subnet_self_link                 = var.subnet_self_link
  cloudflare_zone_id               = var.cloudflare_zone_id
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name

  managed_certificates    = var.int_managed_certificates
  backends                = var.backends
  default_service_key     = var.int_default_service_key
  enable_advanced_routing = true
  labels                  = var.labels
  depends_on              = [module.cr_negs]
}
