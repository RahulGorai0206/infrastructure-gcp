output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}



output "service_account_name" {
  value       = module.service_accounts["auto-desk-booking-scheduled-job-staging"].email
  description = "Name of the created service account name"
}

