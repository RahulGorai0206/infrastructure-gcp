output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}
output "cloud_run_service_name" {
  value       = module.cloud_run_v2["federation-insights"].service_name
  description = "Name of the created service"
}

# output "service_account_name" {
#   value       = module.service_accounts["federation-insights"].email
#   description = "Name of the created service account name"
# }
