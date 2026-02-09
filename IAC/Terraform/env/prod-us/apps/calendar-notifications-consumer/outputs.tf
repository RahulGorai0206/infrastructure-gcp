
output "cloud_run_service_name" {
  value       = module.cloud_run_v2["calendar-notifications-consumer"].service_name
  description = "Name of the created Cloud Run service"
}

output "service_account_name" {
  value       = module.service_accounts["calendar-notifications-consumer"].email
  description = "Email of the created service account"
}
