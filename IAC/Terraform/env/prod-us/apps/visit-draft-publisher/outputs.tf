output "service_account_name" {
  value       = module.service_accounts["visit-draft-publisher"].email
  description = "Name of the created service account name"
}

output "secret_manager_config" {
  description = "The Secret Manager configuration."
  value       = module.secret_manager
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
