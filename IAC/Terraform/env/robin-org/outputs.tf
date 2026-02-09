# Outputs for Rahul Organization resources

output "folder_ids" {
  description = "Map of folder names to their GCP folder IDs"
  value = {
    "Rahul-Production-Folder"       = module.rahul_production_folder.name
    "rahul-agent-production-folder" = module.rahul_agent_production_folder.name
    "Insights-Production-Folder"    = module.insights_production_folder.name
    "Looker-Production-Folder"      = module.looker_production_folder.name
    "Rahul-Staging-Folder"          = module.rahul_staging_folder.name
    "rahul-agent-staging-folder"    = module.rahul_agent_staging_folder.name
    "Insights-Staging-Folder"       = module.insights_staging_folder.name
    "Insights-Staging-AI-Folder"    = module.insights_staging_ai_folder.name
    "management"                    = module.management_folder.name
    "production-us"                 = module.production_us_folder.name
    "production-eu"                 = module.production_eu_folder.name
    "development"                   = module.development_folder.name
    "sandbox"                       = module.sandbox_folder.name
  }
}

output "folder_names" {
  description = "List of all folder names"
  value = [
    "Rahul-Production-Folder",
    "rahul-agent-production-folder",
    "Insights-Production-Folder",
    "Looker-Production-Folder",
    "Rahul-Staging-Folder",
    "rahul-agent-staging-folder",
    "Insights-Staging-Folder",
    "Insights-Staging-AI-Folder",
    "management",
    "production-us",
    "production-eu",
    "development",
    "sandbox"
  ]
}

output "project_ids" {
  description = "Map of project IDs to their GCP project IDs"
  value = {
    "rahul-looker-production"       = module.rahul_looker_production.project_id
    "insights-ai-staging"           = module.insights_ai_staging.project_id
    "insights-shared-staging"       = module.insights_shared_staging.project_id
    "insights-shared-production-us" = module.insights_shared_production_us.project_id
    "insights-ai-production-us"     = module.insights_ai_production_us.project_id
    "insights-ai-production-eu"     = module.insights_ai_production_eu.project_id
    "insights-ai-production-shadow" = module.insights_ai_production_shadow.project_id
    "rahul-agent-production"        = module.rahul_agent_production.project_id
    "rahul-agent-production-shadow" = module.rahul_agent_production_shadow.project_id
    "rahul-agent-production-eu"     = module.rahul_agent_production_eu.project_id
    "rahul-agent-staging"           = module.rahul_agent_staging.project_id
    "rahul-agent-development"       = module.rahul_agent_development.project_id
    "rahul-management"              = module.rahul_management.project_id
    "rahul-production-us"           = module.rahul_production_us.project_id
    "rahul-production-eu"           = module.rahul_production_eu.project_id
    "rbn-development"               = module.rbn_development.project_id
    "rahul-tooling"                 = module.rahul_tooling.project_id
    "rbn-sandbox"                   = module.rbn_sandbox.project_id
  }
}

output "project_names" {
  description = "List of all project names"
  value = [
    module.rahul_looker_production.name,
    module.insights_ai_staging.name,
    module.insights_shared_staging.name,
    module.insights_shared_production_us.name,
    module.insights_ai_production_us.name,
    module.insights_ai_production_eu.name,
    module.insights_ai_production_shadow.name,
    module.rahul_agent_production.name,
    module.rahul_agent_production_shadow.name,
    module.rahul_agent_production_eu.name,
    module.rahul_agent_staging.name,
    module.rahul_agent_development.name,
    module.rahul_management.name,
    module.rahul_production_us.name,
    module.rahul_production_eu.name,
    module.rbn_development.name,
    module.rahul_tooling.name,
    module.rbn_sandbox.name
  ]
}

output "project_numbers" {
  description = "Map of project IDs to their GCP project numbers"
  value = {
    "rahul-looker-production"       = module.rahul_looker_production.number
    "insights-ai-staging"           = module.insights_ai_staging.number
    "insights-shared-staging"       = module.insights_shared_staging.number
    "insights-shared-production-us" = module.insights_shared_production_us.number
    "insights-ai-production-us"     = module.insights_ai_production_us.number
    "insights-ai-production-eu"     = module.insights_ai_production_eu.number
    "insights-ai-production-shadow" = module.insights_ai_production_shadow.number
    "rahul-agent-production"        = module.rahul_agent_production.number
    "rahul-agent-production-shadow" = module.rahul_agent_production_shadow.number
    "rahul-agent-production-eu"     = module.rahul_agent_production_eu.number
    "rahul-agent-staging"           = module.rahul_agent_staging.number
    "rahul-agent-development"       = module.rahul_agent_development.number
    "rahul-management"              = module.rahul_management.number
    "rahul-production-us"           = module.rahul_production_us.number
    "rahul-production-eu"           = module.rahul_production_eu.number
    "rbn-development"               = module.rbn_development.number
    "rahul-tooling"                 = module.rahul_tooling.number
    "rbn-sandbox"                   = module.rbn_sandbox.number
  }
}
