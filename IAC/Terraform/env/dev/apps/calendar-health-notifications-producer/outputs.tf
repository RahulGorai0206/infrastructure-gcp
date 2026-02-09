output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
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

output "cloud_run_job_ids" {
  description = "Map of Cloud Run Job IDs by job name."
  value       = { for k, v in module.cloud_run_jobs : k => v.id }
}

output "cloud_run_job_id" {
  description = "The full Cloud Run Job ID for service."
  value       = module.cloud_run_jobs["dev-calendar-health-notifications-producer-us-east4"].id
}

output "service_account_name" {
  value       = module.service_accounts["calendar-health-notifications-producer"].email
  description = "Name of the created service account name"
}
