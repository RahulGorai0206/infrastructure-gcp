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

resource "google_secret_manager_secret_version" "insights_pipeline_orchestrator_version" {
  secret      = module.secret_manager["insights-pipeline-orchestrator"].id
  secret_data = "{}"
}

resource "google_secret_manager_secret_version" "insights_raw_data_loader_version" {
  secret      = module.secret_manager["insights-raw-data-loader"].id
  secret_data = "{}"
}

resource "google_secret_manager_secret_version" "insights_dbt_version" {
  secret      = module.secret_manager["insights-dbt"].id
  secret_data = "{}"
}

resource "google_secret_manager_secret_version" "insights_cascade_handler_version" {
  secret      = module.secret_manager["insights-cascade-handler"].id
  secret_data = "{}"
}