output "cloud_run_service_name" {
  value       = module.cloud_run_v2.service_name
  description = "Name of the created Cloud Run service"
}

output "cloud_run_service_uri" {
  value       = module.cloud_run_v2.service_uri
  description = "The main URI in which the 1Password SCIM Bridge service is serving traffic"
}

output "service_account_name" {
  value       = module.service_account.email
  description = "Email of the created service account"
}

output "service_account_id" {
  value       = module.service_account.name
  description = "Name/ID of the created service account"
}
