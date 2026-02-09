output "artifact_registry_details" {
  value       = module.app_docker_registry["federation-custom-resource-policy-enforcer"].repo_name
  description = "The details of the Artifact Registry"
}

output "service_account_name" {
  value       = module.service_accounts["federation-custom-resource-policy-enforcer"].email
  description = "Name of the created service account name"
}
