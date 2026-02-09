/******************************************
	Module for Secret Manager
 *****************************************/

module "secret_manager" {
  source      = "../../../../modules/secret-manager"
  for_each    = var.secret_manager
  project_id  = var.service_project_id
  name        = each.value.id
  labels      = each.value.labels
  secret_data = "{}"
}
