output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "service_account_name" {
  value       = module.service_accounts["retention-policy-service"].email
  description = "Name of the created service account name"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["retention-policy-service"].service_name
  description = "Name of the created service"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.neg-name}"]
}
