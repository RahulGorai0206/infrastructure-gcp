output "job_names" {
  description = "A map of configuration names to the created Cloud Run job names."
  value       = module.nightly_calendar_sync.job_names
}

output "scheduler_names" {
  description = "A map of configuration names to the created Cloud Scheduler job names."
  value       = module.nightly_calendar_sync.scheduler_names
}

output "secret_ids" {
  description = "A map of configuration names to the created Secret Manager secret IDs."
  value       = module.nightly_calendar_sync.secret_ids
}