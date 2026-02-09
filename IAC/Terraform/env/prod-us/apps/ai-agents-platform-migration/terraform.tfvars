/******************************************
  Project Configuration
*******************************************/

service_project_id = "rahul-production-us"
region             = "us-east4"

/******************************************
  AI Agents Platform Migration Artifact Registry
*******************************************/


/******************************************
  Service Account Configurations
*******************************************/

service_account_configs = {
  ai-agents-platform-migration = {
    service_account_name = "ai-agents-platform-migration"
    project_level_roles  = ["roles/secretmanager.secretAccessor"]
  }
}
