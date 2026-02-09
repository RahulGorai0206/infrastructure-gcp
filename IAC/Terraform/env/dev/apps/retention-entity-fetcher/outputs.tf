output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "service_account_name" {
  value       = module.service_accounts["retention-entity-fetcher"].email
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
  value       = module.cloud_run_jobs["dev-retention-entity-fetcher-us-east4"].id
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}

output "notification_id" {
  description = "The ID of the created storage notification."
  value       = { for k, v in module.gcs_notification : k => v.notification_id }
}

output "notification_self_link" {
  description = "The URI of the created notification resource."
  value       = { for k, v in module.gcs_notification : k => v.notification_self_link }
}