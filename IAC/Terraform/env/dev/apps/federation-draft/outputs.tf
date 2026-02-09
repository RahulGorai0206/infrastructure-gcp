output "artifact_registry_details" {
  value       = module.app_docker_registry["federation-draft"].repo_name
  description = "The details of the Artifact Registry"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["federation-draft"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["federation-draft"].email
  description = "Name of the created service account name"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : var.neg_name]
}

# output "topic_names" {
#   value       = [for k, v in module.pubsub : v.topic]
#   description = "The name of the Pub/Sub topic created"
# }
