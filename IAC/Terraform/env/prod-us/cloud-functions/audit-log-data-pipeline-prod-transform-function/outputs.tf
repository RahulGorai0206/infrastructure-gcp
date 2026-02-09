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
  value       = module.service_accounts["audit-log-data-pipeline-prod-transform-function"].email
  description = "Name of the created service account name"
}
