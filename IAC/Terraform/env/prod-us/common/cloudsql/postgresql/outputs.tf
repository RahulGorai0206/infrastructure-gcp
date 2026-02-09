output "postgresql_instance" {
  description = "Details for the Cloud SQL Instance"
  value       = module.postgresql_instance
  sensitive   = true
}
