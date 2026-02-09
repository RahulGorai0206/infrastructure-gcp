/******************************************
  Artifact Registry Outputs
*******************************************/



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
