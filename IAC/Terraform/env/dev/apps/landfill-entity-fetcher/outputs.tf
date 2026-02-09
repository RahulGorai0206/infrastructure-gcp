output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}

output "notification_id" {
  description = "The ID of the created storage notification."
  value       = { for k, v in module.gcs_notification : k => v.notification_id }
}

output "notification_self_link" {
  description = "The URI of the created notification resource."
  value       = { for k, v in module.gcs_notification : k => v.notification_self_link }
}