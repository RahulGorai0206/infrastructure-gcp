output "artifact_registry_details" {
  value       = module.app_docker_registry["dev-us-east4-user-upload-service-cron-gar"].repo_name
  description = "The details of the Artifact Registry"
}
