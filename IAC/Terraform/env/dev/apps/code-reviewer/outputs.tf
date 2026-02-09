output "cloud_run_service_name" {
  value       = module.cloud_run_v2["code-reviewer"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["code-reviewer"].email
  description = "Name of the created service account name"
}

