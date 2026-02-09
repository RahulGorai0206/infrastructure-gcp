/******************************************
  Artifact Registry Outputs
*******************************************/

output "artifact_registry_repositories" {
  description = "Details of the created artifact registries."
  value = {
    for key, repo in module.artifact_registry : key => {
      repo_name = repo.repo_name
      region    = repo.region
    }
  }
}


/******************************************
  Cloud Run Job Outputs
*******************************************/

output "ai_agents_platform_migration_job" {
  description = "Details of the created AI agents platform migration job."
  value = {
    name   = "ai-agents-platform-migration"
    region = var.region
  }
}
