output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}

# output "cloud_run_function_service_ids" {
#   description = "The IDs of the deployed Cloud Run Function services."
#   value = {
#     for service_name, service in google_cloud_run_v2_service.main :
#     service_name => service.id
#   }
# }

output "service_account_name" {
  value       = module.service_accounts["weekly-digest-handler-staging"].email
  description = "Name of the created service account name"
}

