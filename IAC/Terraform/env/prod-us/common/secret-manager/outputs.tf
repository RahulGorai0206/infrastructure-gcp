/******************************************
  Secret Manager details
 *****************************************/

output "secret_manager_config" {
  description = "The secret manager configuration created by the module."
  value       = module.secret_manager
}
