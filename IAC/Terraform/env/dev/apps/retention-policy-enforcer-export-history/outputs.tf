output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "service_account_name" {
  value       = module.service_accounts["retention-policy-enforcer-export-history"].email
  description = "Name of the created service account name"
}

output "cloud_run_job_id" {
  description = "The full Cloud Run Job ID for service."
  value       = module.cloud_run_jobs["dev-retention-policy-enforcer-export-history-us-east4"].id
}