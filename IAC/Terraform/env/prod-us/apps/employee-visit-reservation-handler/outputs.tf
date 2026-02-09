output "cloud_run_service_name" {
  value       = module.cloud_run_v2["employee-visit-reservation-handler"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["employee-visit-reservation-handler"].email
  description = "Name of the created service account name"
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
