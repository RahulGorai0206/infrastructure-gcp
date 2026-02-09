/******************************************
  Private DNS Zone Details
*****************************************/

module "dns_private_zones" {
  source                             = "../../../../modules/networking/cloud_dns"
  for_each                           = var.dns_private_zones
  project_id                         = var.host_project_id
  type                               = "private"
  name                               = each.value.name
  description                        = each.value.description
  domain                             = each.value.domain
  labels                             = each.value.labels
  recordsets                         = each.value.recordsets
  private_visibility_config_networks = each.value.private_visibility_config_networks

}