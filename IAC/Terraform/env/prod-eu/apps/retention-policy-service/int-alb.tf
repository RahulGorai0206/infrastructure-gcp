# ----------------------------------------------------------------------------------------
# REGIONAL INTERNAL APPLICATION LOAD BALANCER
# ----------------------------------------------------------------------------------------
module "regional_internal_lb" {
  source = "../../../../modules/networking/loadbalancer/prod-reg-int-lb"

  name               = var.int_lb_name
  region             = var.region
  host_project_id    = var.host_project_id
  service_project_id = var.service_project_id

  network_self_link = "projects/${var.host_project_id}/global/networks/${var.network_name}"
  subnet_self_link  = "projects/${var.host_project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"

  managed_certificates = {
    for k, v in var.int_certificates : k => {
      domain_name              = v.domain_name
      description              = v.description
      zone_id                  = v.zone_id
      create_dns_record        = try(v.create_dns_record, false)
      create_validation_record = try(v.create_validation_record, true)
    }
  }

  default_service_key = keys(var.backends)[0]
  backends            = var.backends

  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name
  cloudflare_zone_id               = var.cloudflare_zone_id

  int_create_address = true
  labels             = var.labels
}
