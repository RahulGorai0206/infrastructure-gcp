output "cloud_run_service_name" {
  value       = module.cloud_run_v2["email-service"].service_name
  description = "Name of the created service"
}

# output "custom_role_name" {
#   value       = module.custom_roles["email-service"].custom_role_id
#   description = "Name of the created custom role name"
# }

output "service_account_name" {
  value       = module.service_accounts["email-service"].email
  description = "Name of the created service account name"
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
