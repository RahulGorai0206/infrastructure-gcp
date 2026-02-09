output "service_account_name" {
  value       = module.service_accounts["weekly-digest-handler-prod"].email
  description = "Name of the created service account name"
}

