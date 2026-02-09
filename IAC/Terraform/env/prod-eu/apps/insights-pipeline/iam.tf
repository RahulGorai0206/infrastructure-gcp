/******************************************
  Module for IAM Service Accounts creation
 *****************************************/

module "service_accounts" {
  for_each             = var.service_account_configs
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

/******************************************
  Secrets IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts[each.value.service_account_key].email}"
}

resource "google_cloud_run_v2_job_iam_member" "job_permissions" {
  for_each = var.cloud_run_job_iam_bindings

  project  = var.service_project_id
  location = var.cloud_run_jobs[each.value.target_job_key].location
  name     = var.cloud_run_jobs[each.value.target_job_key].name
  role     = each.value.role

  member = "serviceAccount:${module.service_accounts[each.value.service_account_key].email}"
}

resource "google_storage_bucket_iam_member" "bucket_permissions" {
  for_each = var.storage_bucket_iam_bindings

  bucket = each.value.bucket_name
  role   = each.value.role
  member = "serviceAccount:${module.service_accounts[each.value.service_account_key].email}"
}

resource "google_project_iam_member" "orchestrator_project_viewer" {
  project = var.service_project_id
  role    = "roles/run.viewer"
  member  = "serviceAccount:${module.service_accounts["insights-pipeline-orchestrator"].email}"
}
