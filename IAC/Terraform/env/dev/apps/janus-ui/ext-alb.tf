# /**
#  * =================================================================
#  * ROOT TERRAFORM CONFIGURATION
#  *
#  * The module handles the creation of all other load balancer 
#  * components for the Shared VPC setup.
#  * =================================================================
#  */

module "shared_vpc_lb" {
  source = "../../../../modules/networking/loadbalancer/external_https_lb"

  host_project_id               = var.host_project_id
  service_project_id            = var.service_project_id
  prefix                        = var.prefix
  name                          = var.name
  certificate_map_name          = var.certificate_map_name
  backend_services              = var.backend_services
  default_backend_key           = var.default_backend_key
  routing_rules                 = var.routing_rules
  backend_buckets               = var.backend_buckets
  enable_http_to_https_redirect = false # Or true
  depends_on                    = [module.cr_negs, module.secret-manager]
}

resource "google_iap_web_backend_service_iam_member" "iap_group_access" {
  for_each = toset(var.iap_authorized_groups)

  project             = var.service_project_id
  web_backend_service = var.iap_backend_service_name
  role                = "roles/iap.httpsResourceAccessor"
  member              = "group:${each.key}"

  depends_on = [module.shared_vpc_lb]
}

resource "google_cloud_run_v2_service_iam_member" "member" {
  for_each = var.cloud_run
  project  = var.service_project_id
  location = each.value.location
  name     = each.value.service_name
  role     = "roles/run.invoker"
  member   = "serviceAccount:service-828407182283@gcp-sa-iap.iam.gserviceaccount.com"
}
