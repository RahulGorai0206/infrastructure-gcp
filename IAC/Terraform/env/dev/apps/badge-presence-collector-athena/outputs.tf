output "artifact_registry_details" {
  value       = module.app_docker_registry["dev-us-east4-badge-presence-collector-athena-gar"].repo_name
  description = "The details of the Artifact Registry"
}

output "service_account_name" {
  value       = module.service_accounts["badge-presence-collector-athena"].email
  description = "Name of the created service account name"
}

output "created_scheduler_jobs" {
  description = "A map of the created Cloud Scheduler jobs and their attributes."
  value = {
    for key, job in module.scheduler_jobs : key => {
      id         = job.scheduler_job_id
      name       = job.scheduler_job_name
      schedule   = job.scheduler_job_schedule
      state      = job.scheduler_job_state
      target_uri = job.scheduler_job_target_uri
    }
  }
}

output "cloud_run_job_id" {
  description = "The full Cloud Run Job ID for service."
  value       = module.cloud_run_jobs["dev-badge-presence-collector-athena-us-east4"].id
}