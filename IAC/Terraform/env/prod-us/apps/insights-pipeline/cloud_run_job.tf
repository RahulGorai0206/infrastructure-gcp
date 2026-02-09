module "cloud_run_jobs" {
  source   = "../../../../modules/cloud-run-job"
  for_each = var.cloud_run_jobs

  project_id                    = var.service_project_id
  name                          = each.value.name
  location                      = each.value.location
  image                         = each.value.image
  argument                      = each.value.argument
  cloud_run_deletion_protection = each.value.cloud_run_deletion_protection
  container_command             = each.value.container_command
  env_secret_vars               = each.value.env_secret_vars
  env_vars                      = each.value.env_vars
  exec                          = each.value.exec
  labels                        = each.value.labels
  launch_stage                  = each.value.launch_stage
  limits                        = each.value.limits
  max_retries                   = each.value.max_retries
  parallelism                   = each.value.parallelism
  service_account_email         = each.value.service_account_email
  task_count                    = each.value.task_count
  timeout                       = each.value.timeout
  volume_mounts                 = each.value.volume_mounts
  volumes                       = each.value.volumes
  vpc_access                    = each.value.vpc_access

  depends_on = [
    module.service_accounts,
    google_secret_manager_secret_version.insights_pipeline_orchestrator_version,
    google_secret_manager_secret_version.insights_raw_data_loader_version,
    google_secret_manager_secret_version.insights_dbt_version,
    google_secret_manager_secret_version.insights_cascade_handler_version
  ]
}
