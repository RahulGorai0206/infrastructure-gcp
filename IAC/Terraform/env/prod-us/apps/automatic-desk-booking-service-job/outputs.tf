output "cloud_run_job_ids" {
  description = "Map of Cloud Run Job IDs by job name."
  value       = { for k, v in module.cloud_run_jobs : k => v.id }
}

output "cloud_run_job_id" {
  description = "The full Cloud Run Job ID for service."
  value       = module.cloud_run_jobs["automatic-desk-booking-scheduler-job"].id
}
