/**
 * =================================================================
 * ROOT TERRAFORM CONFIGURATION
 *
 * The module handles the creation of all other load balancer
 * components for the Shared VPC setup.
 * =================================================================
 */

module "shared_vpc_lb" {
  source = "../../../../modules/networking/loadbalancer/external_https_lb"

  host_project_id               = var.host_project_id
  service_project_id            = var.service_project_id
  prefix                        = var.prefix
  name                          = var.ext_lb_name
  create_static_ip              = var.create_static_ip
  existing_static_ip_address    = var.existing_static_ip_address
  certificate_map_name          = var.certificate_map_name
  backend_services              = var.backend_services
  default_backend_key           = var.default_backend_key
  routing_rules                 = var.routing_rules
  backend_buckets               = var.backend_buckets
  enable_http_to_https_redirect = var.enable_http_to_https_redirect
  ssl_policy                    = var.ssl_policy
  depends_on                    = [module.cr_negs]
}
