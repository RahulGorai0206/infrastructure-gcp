/******************************************
  Project Configuration
*******************************************/

service_project_id = "rbn-development"
region             = "us-east4"

/******************************************
  AI Agents Platform Migration Artifact Registry
*******************************************/

repo = {
  ai_agents_platform_migration = {
    repo_name   = "ai-agents-platform-migration"
    region      = "us-east4"
    format      = "DOCKER"
    description = "Artifact registry for AI agents platform migration service"
    labels = {
      environment = "dev"
    }
    immutable_tags = false
    cleanup_policies = {
      "policy_1" = {
        action = "DELETE"
        condition = {
          tag_state  = "UNTAGGED"
          older_than = "7d"
        }
      }
    }
  }
}

/******************************************
  Service Account Configurations
*******************************************/

service_account_configs = {
  ai-agents-platform-migration = {
    service_account_name = "ai-agents-platform-migration"
    project_level_roles  = ["roles/secretmanager.secretAccessor"]
  }
}
