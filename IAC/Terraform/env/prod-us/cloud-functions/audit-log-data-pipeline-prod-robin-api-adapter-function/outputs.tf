output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}

output "cloud_run_function_service_ids" {
  description = "The IDs of the deployed Cloud Run Function services."
  value = {
    for service_name, service in module.cloud_run_v2_service :
    service_name => service.id
  }
}

output "cloud_run_function_service_urls" {
  description = "The URLs of the deployed Cloud Run Function services."
  value = {
    for service_name, service in module.cloud_run_v2_service :
    service_name => service.uri
  }
}


output "service_account_name" {
  value       = module.service_accounts["audit-log-data-pipeline-prod-rahul-api-adapter-function"].email
  description = "Name of the created service account name"
}

output "trigger_ids" {
  description = "A map of Eventarc trigger IDs."
  value       = { for k, v in module.eventarc_trigger : k => v.trigger_id }
}
