output "job_name" {
  description = "Name of the created Cloud Run migration job"
  value       = google_cloud_run_v2_job.migration_job.name
}