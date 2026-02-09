# output "topic_names" {
#   value       = [for k, v in module.pubsub : v.topic]
#   description = "The name of the Pub/Sub topic created"
# }

# output "all_function_names" {
#   description = "A list of names of all deployed Cloud Functions."
#   value       = [for k, v in module.cloud_functions2 : v.function_name]
# }

# output "all_function_uris" {
#   description = "A list of URIs for all deployed Cloud Functions."
#   value       = [for k, v in module.cloud_functions2 : v.function_uri]
# }

# # output "eventarc_trigger_ids" {
# #   description = "A map of IDs for all created Eventarc triggers."
# #   # Create a map where keys are trigger names and values are their IDs
# #   value       = { for trigger_name, module_instance in module.eventarc_trigger_instances : trigger_name => module_instance.trigger_id }
# # }


output "cloud_run_function_service_ids" {
  description = "The IDs of the deployed Cloud Run Function services."
  value = {
    for service_name, service in module.cloud_run_v2_service :
    service_name => service.id
  }
}

output "service_account_name" {
  value       = module.service_accounts["health-checkpoints-handler-prod"].email
  description = "Name of the created service account name"
}
