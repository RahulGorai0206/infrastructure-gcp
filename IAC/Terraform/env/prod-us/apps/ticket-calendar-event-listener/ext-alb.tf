# /**
#  * =================================================================
#  * ROOT TERRAFORM CONFIGURATION
#  *
#  * The module handles the creation of all other load balancer 
#  * components for the Shared VPC setup.
#  * =================================================================
#  */


# resource "google_compute_managed_ssl_certificate" "main_cert" {
#   project  = var.host_project_id
#   name     = "${var.prefix}-${var.name}-managed-cert"
#   managed {
#     domains = [var.domain]
#   }
# }

# module "shared_vpc_lb" {
#   source = "../../../../modules/networking/loadbalancer/external_https_lb"
#   host_project_id    = var.host_project_id
#   service_project_id = var.service_project_id
#   prefix             = var.prefix
#   name               = var.name
#   backend_config     = var.backend_config
#   ssl_certificates_list = [google_compute_managed_ssl_certificate.main_cert.self_link]
#   routing_rules = var.routing_rules
#   enable_cdn = false
# }
