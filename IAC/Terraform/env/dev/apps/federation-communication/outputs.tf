output "artifact_registry_details" {
  value       = module.app_docker_registry["federation-communication"].repo_name
  description = "The details of the Artifact Registry"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["federation-communication"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["federation-communication"].email
  description = "Name of the created service account name"
}
