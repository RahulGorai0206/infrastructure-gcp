/******************************************
	Module for Secret Manager
 *****************************************/

module "secret_manager" {
  source     = "../../../../modules/secret-manager"
  for_each   = var.secret_manager
  project_id = var.service_project_id
  name       = each.value.id
  labels     = each.value.labels
}

/******************************************
  Moved blocks for resource renames
 *****************************************/

moved {
  from = module.secret-manager["secret_manager_01"]
  to   = module.secret_manager["secret_manager_01"]
}

moved {
  from = module.secret-manager["secret_manager_02"]
  to   = module.secret_manager["secret_manager_02"]
}
