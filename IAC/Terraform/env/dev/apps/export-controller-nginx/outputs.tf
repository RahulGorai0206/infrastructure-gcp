output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["export-controller-nginx"].service_name
  description = "Name of the created service"
}

# output "custom_role_name" {
#   value       = module.custom_roles["export-controller-nginx"].custom_role_id
#   description = "Name of the created custom role name"
# }

output "service_account_name" {
  value       = module.service_accounts["export-controller-nginx"].email
  description = "Name of the created service account name"
}
