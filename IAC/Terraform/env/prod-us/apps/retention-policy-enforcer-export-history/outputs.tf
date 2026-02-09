output "service_account_name" {
  value       = module.service_accounts["retention-policy-enforcer-export-history"].email
  description = "Name of the created service account name"
}

output "cloud_run_job_id" {
  description = "The full Cloud Run Job ID for service."
  value       = module.cloud_run_jobs["retention-policy-enforcer-export-history-job"].id
}
