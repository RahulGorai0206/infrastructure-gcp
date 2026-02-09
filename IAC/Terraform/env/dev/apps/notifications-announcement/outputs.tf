output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["notifications-announcement"].service_name
  description = "Name of the created service"
}


output "service_account_name" {
  value       = module.service_accounts["notifications-announcement"].email
  description = "Name of the created service account name"
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
