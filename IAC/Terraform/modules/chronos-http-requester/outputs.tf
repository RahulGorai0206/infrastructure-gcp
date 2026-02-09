output "job_names" {
  description = "A map of configuration names to the created Cloud Run job names."
  value       = { for name, job in google_cloud_run_v2_job.chronos_http_requester_job : name => job.name }
}

output "scheduler_names" {
  description = "A map of configuration names to the created Cloud Scheduler job names."
  value       = { for name, scheduler in google_cloud_scheduler_job.chronos_scheduler_job : name => scheduler.name }
}

output "secret_ids" {
  description = "A map of configuration names to the created Secret Manager secret IDs."
  value       = { for name, secret in google_secret_manager_secret.secret : name => secret.id }
}
