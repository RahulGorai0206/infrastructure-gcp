# Rahul Organization Configuration - Migrated from Pulumi
# This follows the same hierarchical structure as the Pulumi code

# =============================================================================
# ORGANIZATION CONFIGURATION
# =============================================================================
locals {
  organization_id    = "482759337231"
  billing_account_id = "013765-3EEE3B-AC46D5"
  # IAM Groups and Service Accounts
  insights_project_editors = [
    "group:eng7@rahul.com",
    "group:insights-admin@rahul.com",
    "group:insights-read-only@rahul.com",
    "group:insights-developer@rahul.com",
    "group:insights-data-engineer@rahul.com",
  ]

  insights_engineers = [
    "group:eng7@rahul.com",
    "group:insights-admin@rahul.com",
    "group:insights-developer@rahul.com",
    "group:insights-data-engineer@rahul.com",
  ]
  dd_sa_email    = "serviceAccount:datadog-sa@rahulcompliance.iam.gserviceaccount.com"
  dd_sa_email_eu = "serviceAccount:datadog-sa-eu@rahulcompliance.iam.gserviceaccount.com"

  project_viewers = [
    "serviceAccount:datadog-sa@rahulcompliance.iam.gserviceaccount.com",
    "serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com",
  ]

  project_owners = [
    local.sysops_group,
    "serviceAccount:github-actions-oidc-sa@rahulcompliance.iam.gserviceaccount.com",
  ]

  # Database Access Groups - Production US
  prod_us_ro_groups = [
    "group:prodpgrous@rahul.com",
    "group:prodmysqlrous@rahul.com",
  ]
  prod_us_rw_groups = [
    "group:prodpgrwus@rahul.com",
    "group:prodmysqlrwus@rahul.com",
  ]

  # Database Access Groups - Production EU
  prod_eu_ro_groups = [
    "group:prodpgroeu@rahul.com",
    "group:prodmysqlroeu@rahul.com",
  ]
  prod_eu_rw_groups = [
    "group:prodpgrweu@rahul.com",
    "group:prodmysqlrweu@rahul.com",
  ]

  # Database Access Groups - Development
  dev_ro_groups = [
    "group:devpgrous@rahul.com",
    "group:devmysqlrous@rahul.com",
  ]
  dev_rw_groups = [
    "group:devpgrwus@rahul.com",
    "group:devmysqlrwus@rahul.com",
  ]

  # General IAM Groups and Service Accounts
  sysops_group                        = "group:sysops@rahul.com"
  eng7_group                          = "group:eng7@rahul.com"
  power_users_gcp_group               = "group:power-users-gcp@rahul.com"
  agentspace_group                    = "group:agentspace-users@rahul.com"
  softwareengineer_viewonly_gcp_group = "group:softwareengineer-viewonly-gcp@rahul.com"
  softwareengineer_production_group   = "group:softwareengineerproduction@rahul.com"
  softwareengineer_staging_gcp_group  = "group:softwareengineer-staging-gcp@rahul.com"
  productanalytics_group              = "group:productanalytics@rahul.com"
  softwareengineer_group              = "group:softwareengineer@rahul.com"
  gcp_organization_admin_group        = "group:gcp-organization-admin@rahul.com"
  datadog_gci_sa_email                = "ddgci-3b39afba10e8e5d54c64@datadog-gci-sts-us1-prod.iam.gserviceaccount.com"
  datadog_gci_sa_email_us5            = "ddgci-5fda3fc1d4cef30513c7@datadog-gci-sts-us5-prod.iam.gserviceaccount.com"
  datadog_gci_sa_email_eu             = "ddgci-81e48f4446a81b1d8a8e@datadog-gci-sts-eu1-prod.iam.gserviceaccount.com"
  gcp_organization_admin = [
    local.gcp_organization_admin_group,
    local.sysops_group
  ]

}

# =============================================================================
# ORGANIZATION MODULE
# =============================================================================

module "organization" {
  source = "../../modules/organization"

  organization_id    = local.organization_id
  billing_account_id = local.billing_account_id

  organization_iam_members_bindings = {
    # GCP Organization Admin roles
    "roles/editor"                          = local.gcp_organization_admin
    "roles/viewer"                          = local.gcp_organization_admin
    "roles/cloudkms.cryptoOperator"         = local.gcp_organization_admin
    "roles/resourcemanager.projectIamAdmin" = local.gcp_organization_admin
    "roles/iam.serviceAccountAdmin"         = local.gcp_organization_admin
    "roles/storage.objectUser"              = local.gcp_organization_admin
    "roles/resourcemanager.tagAdmin"        = local.gcp_organization_admin
    "roles/resourcemanager.tagUser"         = local.gcp_organization_admin
    "roles/cloudsql.instanceUser"           = [local.sysops_group]
    "roles/cloudsql.admin"                  = [local.sysops_group]
    "roles/pubsub.publisher"                = [local.softwareengineer_viewonly_gcp_group]
    "roles/pubsub.subscriber"               = [local.softwareengineer_viewonly_gcp_group]
    "roles/compute.viewer"                  = [local.softwareengineer_viewonly_gcp_group]
    "roles/monitoring.viewer"               = [local.softwareengineer_viewonly_gcp_group]
    "roles/securitycenter.admin"            = concat([local.sysops_group], [local.power_users_gcp_group])
    "roles/billing.viewer"                  = concat([local.sysops_group], [local.power_users_gcp_group])
    "roles/billing.admin"                   = concat([local.sysops_group], [local.power_users_gcp_group])
    "roles/cloudsupport.admin"              = concat([local.sysops_group], [local.power_users_gcp_group])
    # Note: roles/cloudsupport.techSupportAdmin is not supported at organization level
    "roles/cloudsupport.techSupportEditor" = concat([local.sysops_group], [local.power_users_gcp_group, local.softwareengineer_viewonly_gcp_group])

    # GitHub Actions service account roles
    "roles/iam.workloadIdentityPoolViewer"    = ["serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"]
    "roles/owner"                             = concat(["serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"], local.gcp_organization_admin)
    "roles/resourcemanager.organizationAdmin" = ["serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"]
    "roles/iam.serviceAccountUser"            = ["serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"]
  }
}

# =============================================================================
# FOLDER MODULES
# =============================================================================

module "rahul_production_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Rahul-Production-Folder"
  parent       = "organizations/${local.organization_id}"
  iam_members_bindings = {
    "roles/owner"                                                     = local.project_owners
    "roles/editor"                                                    = [local.power_users_gcp_group]
    "roles/cloudsupport.techSupportEditor"                            = [local.power_users_gcp_group]
    "roles/iam.serviceAccountUser"                                    = [local.softwareengineer_viewonly_gcp_group]
    "organizations/${local.organization_id}/roles/IAPTunnelingRole"   = [local.softwareengineer_viewonly_gcp_group]
    "organizations/${local.organization_id}/roles/CloudSchedulerRole" = [local.softwareengineer_viewonly_gcp_group]
    "roles/secretmanager.admin"                                       = [local.softwareengineer_viewonly_gcp_group]
    "roles/run.developer"                                             = [local.softwareengineer_viewonly_gcp_group]
    "roles/aiplatform.user"                                           = [local.softwareengineer_production_group]
    "roles/monitoring.dashboardEditor"                                = [local.softwareengineer_production_group]
  }
}

module "rahul_agent_production_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "rahul-agent-production-folder"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/viewer"              = [local.eng7_group]
    "roles/secretmanager.admin" = [local.softwareengineer_viewonly_gcp_group]
  }
}

module "insights_production_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Insights-Production-Folder"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/editor"                                                             = local.insights_project_editors
    "roles/viewer"                                                             = local.project_viewers
    "roles/run.invoker"                                                        = local.insights_engineers
    "roles/composer.user"                                                      = concat(local.insights_engineers, ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"])
    "roles/aiplatform.user"                                                    = local.insights_engineers
    "roles/artifactregistry.reader"                                            = local.insights_engineers
    "roles/secretmanager.secretAccessor"                                       = local.insights_engineers
    "roles/secretmanager.secretVersionAdder"                                   = local.insights_engineers
    "roles/secretmanager.secretVersionManager"                                 = local.insights_engineers
    "roles/storage.objectUser"                                                 = ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"]
    "roles/artifactregistry.writer"                                            = ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"]
    "organizations/${local.organization_id}/roles/InsightsGhaDeploymentSaRole" = ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"]
  }
}

module "looker_production_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Looker-Production-Folder"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/editor"                         = [local.productanalytics_group]
    "roles/cloudsupport.techSupportEditor" = [local.productanalytics_group]
  }
}

module "management_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "management"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/viewer"                = [local.dd_sa_email, local.dd_sa_email_eu]
    "roles/compute.networkViewer" = [local.softwareengineer_production_group]
  }
}

module "production_us_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "production-us"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/viewer"              = [local.productanalytics_group, local.softwareengineer_viewonly_gcp_group, local.dd_sa_email]
    "roles/bigquery.jobUser"    = [local.productanalytics_group]
    "roles/bigquery.dataViewer" = [local.productanalytics_group]
    "roles/owner"               = [local.power_users_gcp_group]
  }
}

module "production_eu_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "production-eu"
  parent       = module.rahul_production_folder.name
  iam_members_bindings = {
    "roles/viewer"              = [local.productanalytics_group, local.softwareengineer_viewonly_gcp_group, local.dd_sa_email_eu]
    "roles/bigquery.jobUser"    = [local.productanalytics_group]
    "roles/bigquery.dataViewer" = [local.productanalytics_group]
    "roles/owner"               = [local.power_users_gcp_group]
  }
}

module "rahul_staging_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Rahul-Staging-Folder"
  parent       = "organizations/${local.organization_id}"
  iam_members_bindings = {
    "roles/viewer"                                                    = [local.dd_sa_email]
    "roles/owner"                                                     = local.project_owners
    "roles/cloudsupport.techSupportEditor"                            = [local.power_users_gcp_group]
    "roles/editor"                                                    = [local.power_users_gcp_group]
    "roles/iam.serviceAccountUser"                                    = [local.softwareengineer_viewonly_gcp_group]
    "organizations/${local.organization_id}/roles/IAPTunnelingRole"   = [local.eng7_group, local.softwareengineer_viewonly_gcp_group]
    "organizations/${local.organization_id}/roles/CloudSchedulerRole" = [local.softwareengineer_viewonly_gcp_group]
    "roles/secretmanager.admin"                                       = [local.softwareengineer_viewonly_gcp_group]
    "roles/run.developer"                                             = [local.softwareengineer_viewonly_gcp_group]
    "roles/aiplatform.user"                                           = [local.softwareengineer_staging_gcp_group]
    "roles/monitoring.dashboardEditor"                                = [local.softwareengineer_staging_gcp_group]
  }
}

module "rahul_agent_staging_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "rahul-agent-staging-folder"
  parent       = module.rahul_staging_folder.name
  iam_members_bindings = {
    "roles/viewer" = [local.eng7_group]
  }
}

module "insights_staging_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Insights-Staging-Folder"
  parent       = module.rahul_staging_folder.name
  iam_members_bindings = {
    "roles/editor"                                                             = local.insights_project_editors
    "roles/viewer"                                                             = local.project_viewers
    "roles/run.invoker"                                                        = local.insights_engineers
    "roles/composer.user"                                                      = concat(local.insights_engineers, ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"])
    "roles/aiplatform.user"                                                    = local.insights_engineers
    "roles/artifactregistry.reader"                                            = local.insights_engineers
    "roles/secretmanager.secretAccessor"                                       = local.insights_engineers
    "roles/secretmanager.secretVersionAdder"                                   = local.insights_engineers
    "roles/secretmanager.secretVersionManager"                                 = local.insights_engineers
    "roles/storage.objectUser"                                                 = concat(local.insights_engineers, ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"])
    "roles/artifactregistry.writer"                                            = concat(local.insights_engineers, ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"])
    "organizations/${local.organization_id}/roles/InsightsGhaDeploymentSaRole" = ["serviceAccount:insights-gha-deployment-sa@rahulcompliance.iam.gserviceaccount.com"]
  }
}

module "insights_staging_ai_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "Insights-Staging-AI-Folder"
  parent       = module.insights_staging_folder.name
}

module "development_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "development"
  parent       = module.rahul_staging_folder.name
  iam_members_bindings = {
    "roles/viewer"                  = [local.productanalytics_group, local.softwareengineer_viewonly_gcp_group, local.softwareengineer_staging_gcp_group]
    "roles/bigquery.jobUser"        = [local.productanalytics_group]
    "roles/bigquery.dataViewer"     = [local.productanalytics_group]
    "roles/secretmanager.admin"     = [local.softwareengineer_staging_gcp_group]
    "roles/artifactregistry.writer" = [local.softwareengineer_staging_gcp_group]
    "roles/owner"                   = [local.power_users_gcp_group]
    "roles/run.developer"           = [local.eng7_group]
  }
}

module "sandbox_folder" {
  source       = "../../modules/gcp_folder"
  display_name = "sandbox"
  parent       = "organizations/${local.organization_id}"
  iam_members_bindings = {
    "roles/owner" = [local.softwareengineer_group]
  }
}

# =============================================================================
# PRODUCTION PROJECTS
# =============================================================================

# Looker Production Project
module "rahul_looker_production" {
  source             = "../../modules/gcp_project"
  name               = "Rahul-Looker-Production"
  project_id         = "rahul-looker-production"
  billing_account_id = local.billing_account_id
  folder_id          = module.looker_production_folder.name

  labels = {
    team = "productanalytics"
  }

  env_tag = "production"
}

# Insights Production Projects
module "insights_shared_production_us" {
  source             = "../../modules/gcp_project"
  name               = "insights-shared-production-us"
  project_id         = "insights-shared-production-us"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_production_folder.name

  labels = {
    team = "insights"
  }

  env_tag = "production-shadow"
}

module "insights_ai_production_us" {
  source             = "../../modules/gcp_project"
  name               = "Insights-Ai-Production-US"
  project_id         = "insights-ai-production-us"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_production_folder.name

  labels = {
    team = "insights"
  }

  iam_members_bindings = {
    "roles/secretmanager.secretAccessor" = ["serviceAccount:518229200966-compute@developer.gserviceaccount.com"]
  }

  env_tag = "production"
}

module "insights_ai_production_eu" {
  source             = "../../modules/gcp_project"
  name               = "Insights-Ai-Production-EU"
  project_id         = "insights-ai-production-eu"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_production_folder.name

  labels = {
    team = "insights"
  }

  env_tag = "production"
}

module "insights_ai_production_shadow" {
  source             = "../../modules/gcp_project"
  name               = "Insights-Ai-Production-Shadow"
  project_id         = "insights-ai-production-shadow"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_production_folder.name

  labels = {
    team = "insights"
  }

  iam_members_bindings = {
    "roles/secretmanager.secretAccessor" = ["serviceAccount:228055459647-compute@developer.gserviceaccount.com"]
    "roles/composer.ServiceAgentV2Ext"   = ["serviceAccount:service-849249842301@cloudcomposer-accounts.iam.gserviceaccount.com"]
  }

  env_tag = "production-shadow"
}



# Rahul Agent Production Projects
module "rahul_agent_production" {
  source             = "../../modules/gcp_project"
  name               = "rahul-agent-production"
  project_id         = "rahul-agent-production"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_agent_production_folder.name

  env_tag = "production"
}

module "rahul_agent_production_shadow" {
  source             = "../../modules/gcp_project"
  name               = "rahul-agent-production-shadow"
  project_id         = "rahul-agent-production-shadow"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_agent_production_folder.name

  env_tag = "production-shadow"
}

module "rahul_agent_production_eu" {
  source             = "../../modules/gcp_project"
  name               = "rahul-agent-production-eu"
  project_id         = "rahul-agent-production-eu"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_agent_production_folder.name

  env_tag = "production"
}

# Management Project
module "rahul_management" {
  source             = "../../modules/gcp_project"
  name               = "rahul-management"
  project_id         = "rahul-management"
  billing_account_id = local.billing_account_id
  folder_id          = module.management_folder.name

  env_tag = "production"
}

# RahulCompliance Project (organization-level)
module "rahulcompliance" {
  source             = "../../modules/gcp_project"
  name               = "RahulCompliance"
  project_id         = "rahulcompliance"
  billing_account_id = local.billing_account_id
  org_id             = local.organization_id
  enable_tagging     = false

  labels = {
    environment = "rahul-org"
    managed_by  = "terraform"
  }

  iam_members_bindings = {
    "roles/editor"                                                                    = [local.sysops_group]
    "roles/iam.roleAdmin"                                                             = [local.sysops_group]
    "roles/iam.serviceAccountAdmin"                                                   = [local.sysops_group]
    "roles/resourcemanager.projectIamAdmin"                                           = [local.sysops_group]
    "roles/cloudkms.cryptoOperator"                                                   = [local.eng7_group, local.sysops_group, "serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"]
    "roles/storage.objectUser"                                                        = [local.eng7_group, local.sysops_group, "serviceAccount:${google_service_account.rahulcompliance_github_actions_oidc_sa.email}"]
    "roles/iam.serviceAccountTokenCreator"                                            = ["serviceAccount:${local.datadog_gci_sa_email}", "serviceAccount:${local.datadog_gci_sa_email_eu}", "serviceAccount:${local.datadog_gci_sa_email_us5}"]
    (google_project_iam_custom_role.rahulcompliance_workload_identity_pool_user.name) = [local.sysops_group]
  }
}



# Production US Project
module "rahul_production_us" {
  source             = "../../modules/gcp_project"
  name               = "rahul-production-us"
  project_id         = "rahul-production-us"
  billing_account_id = local.billing_account_id
  folder_id          = module.production_us_folder.name

  iam_members_bindings = {
    "roles/container.clusterViewer" = [local.eng7_group]
    "roles/container.developer"     = [local.eng7_group]
  }

  env_tag = "production"
}

# Production EU Project
module "rahul_production_eu" {
  source             = "../../modules/gcp_project"
  name               = "rahul-production-eu"
  project_id         = "rahul-production-eu"
  billing_account_id = local.billing_account_id
  folder_id          = module.production_eu_folder.name

  iam_members_bindings = {
    "roles/container.clusterViewer" = [local.eng7_group]
    "roles/container.developer"     = [local.eng7_group]
  }

  env_tag = "production-eu"
}

# =============================================================================
# STAGING PROJECTS
# =============================================================================

# Insights Staging Projects
module "insights_ai_staging" {
  source             = "../../modules/gcp_project"
  name               = "Insights-AI-Staging"
  project_id         = "insights-ai-staging"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_staging_ai_folder.name

  labels = {
    team = "insights"
  }

  env_tag = "staging"
}

module "insights_shared_staging" {
  source             = "../../modules/gcp_project"
  name               = "Insights-Shared-Staging"
  project_id         = "insights-shared-staging"
  billing_account_id = local.billing_account_id
  folder_id          = module.insights_staging_folder.name

  labels = {
    team = "insights"
  }

  env_tag = "staging"
}

# Rahul Agent Staging Projects
module "rahul_agent_staging" {
  source             = "../../modules/gcp_project"
  name               = "rahul-agent-staging"
  project_id         = "rahul-agent-staging"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_agent_staging_folder.name

  env_tag = "staging"
}

module "rahul_agent_development" {
  source             = "../../modules/gcp_project"
  name               = "rahul-agent-development"
  project_id         = "rahul-agent-development"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_agent_staging_folder.name

  env_tag = "development"
}

# Development Projects
module "rbn_development" {
  source             = "../../modules/gcp_project"
  name               = "rbn-development"
  project_id         = "rbn-development"
  billing_account_id = local.billing_account_id
  folder_id          = module.development_folder.name
  iam_members_bindings = {
    "roles/container.clusterViewer"  = [local.eng7_group]
    "roles/container.developer"      = [local.eng7_group]
    "roles/managedkafka.topicEditor" = [local.eng7_group]
    "roles/cloudsql.instanceUser"    = [local.softwareengineer_viewonly_gcp_group]
    "roles/storage.objectUser" = [
      "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.jenkins_dev_pool.name}/*"
    ]
  }

  # Custom role for Kubernetes operations
  custom_roles = [
    {
      role_id     = "InsightsK8sRole"
      title       = "Insights Kubernetes Role"
      description = "Custom role for Kubernetes operations"
      permissions = [
        "container.pods.portForward",
        "container.pods.exec",
        "container.secrets.list",
        "container.secrets.create",
        "container.secrets.delete",
        "container.secrets.get",
        "container.secrets.update"
      ]
    }
  ]

  # Bind custom role to eng7 group
  custom_role_bindings = {
    "projects/rbn-development/roles/InsightsK8sRole" = [local.eng7_group]
  }

  env_tag = "development"
}

# =============================================================================
# RBN-DEVELOPMENT GITHUB OAUTH SERVICE ACCOUNT
# =============================================================================

# Service Account for GitHub OAuth
resource "google_service_account" "rbn_development_github_oauth_sa" {
  project      = module.rbn_development.project_id
  account_id   = "dev-github-oauth-sa"
  display_name = "dev-github-oauth-sa"
}

# Workload Identity Pool for GitHub Actions
resource "google_iam_workload_identity_pool" "rbn_development_github_pool" {
  project                   = "828407182283"
  workload_identity_pool_id = "github"
  display_name              = "dev-github-actions-pool"
  description               = "Identity pool for GitHub Actions"
  disabled                  = false
}

# OIDC Provider for GitHub Actions
resource "google_iam_workload_identity_pool_provider" "rbn_development_github_provider" {
  project                            = "828407182283"
  workload_identity_pool_id          = google_iam_workload_identity_pool.rbn_development_github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "dev-github-provider"
  display_name                       = "Provider for Github Actions"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_condition = "assertion.repository_owner == 'rahul'"
  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.actor"            = "assertion.actor"
    "attribute.repository"       = "assertion.repository"
    "attribute.repository_owner" = "assertion.repository_owner"
  }
}

# IAM bindings for the GitHub OAuth service account
resource "google_project_iam_member" "rbn_development_github_oauth_roles" {
  for_each = toset([
    "roles/artifactregistry.writer",
    "roles/dataflow.developer",
    "roles/iam.serviceAccountUser",
    "roles/run.developer",
    "roles/run.sourceDeveloper",
    "roles/storage.objectAdmin",
    "roles/storage.objectUser"
  ])

  project = module.rbn_development.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.rbn_development_github_oauth_sa.email}"
}

# Allow WIF pool to impersonate the dataproc export service accounts
resource "google_service_account_iam_member" "dataproc_exports_wif_users" {
  for_each = toset([
    "projects/rbn-development/serviceAccounts/dev-dataproc-exports-sa@rbn-development.iam.gserviceaccount.com",
    "projects/rahul-production-us/serviceAccounts/prod-us-dataproc-exports-sa@rahul-production-us.iam.gserviceaccount.com",
    "projects/rahul-production-eu/serviceAccounts/prod-eu-dataproc-exports-sa@rahul-production-eu.iam.gserviceaccount.com"
  ])

  service_account_id = each.value
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.rbn_development_github_pool.name}/attribute.repository_owner/rahul"
}

# Allow WIF pool to impersonate the GitHub OAuth service account
resource "google_service_account_iam_member" "rbn_development_github_oauth_wif_user" {
  service_account_id = google_service_account.rbn_development_github_oauth_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/github/attribute.repository_owner/rahul"
}

# Allow Jenkins role to impersonate the GitHub OAuth service account
resource "google_service_account_iam_member" "rbn_development_github_oauth_jenkins_role_wif_user" {
  service_account_id = google_service_account.rbn_development_github_oauth_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool/attribute.aws_role/arn:aws:iam::290444451957:role/jenkins-role"
}

# Allow Jenkins assumed role to impersonate the GitHub OAuth service account
resource "google_service_account_iam_member" "rbn_development_github_oauth_jenkins_assumed_role_wif_user" {
  service_account_id = google_service_account.rbn_development_github_oauth_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool/attribute.aws_role/arn:aws:sts::290444451957:assumed-role/rahul-build-JenkinsEC2RoleFBC6D06B-15N9AFITTR2Y5"
}

# =============================================================================
# JENKINS WORKLOAD IDENTITY FEDERATION
# =============================================================================

# Workload Identity Pool for Jenkins
resource "google_iam_workload_identity_pool" "jenkins_dev_pool" {
  workload_identity_pool_id = "jenkins-dev-pool"
  display_name              = "jenkins-dev-pool"
  description               = "jenkins-dev-pool"
  project                   = "828407182283"
}

# AWS Provider for Jenkins Workload Identity Pool
resource "google_iam_workload_identity_pool_provider" "jenkins_aws_provider" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.jenkins_dev_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "jenkins-aws-provider-01"
  project                            = "828407182283"

  aws {
    account_id = "290444451957"
  }

  attribute_condition = "assertion.arn.startsWith('arn:aws:sts::290444451957:assumed-role/')"

  attribute_mapping = {
    "attribute.account"          = "assertion.account"
    "attribute.aws_ec2_instance" = "assertion.arn.extract('assumed-role/{role_and_session}').extract('/{session}')"
    "attribute.aws_role"         = "assertion.arn.extract('assumed-role/{role}/')"
    "google.subject"             = "assertion.arn"
  }
}

# =============================================================================
# CloudSQL Access Control
# =============================================================================

module "db_access_development" {
  source                   = "../../modules/db-access"
  project_id               = "rbn-development"
  ro_groups                = local.dev_ro_groups
  rw_groups                = local.dev_rw_groups
  db_writer_instance_names = ["dev-us-east4-mysql-01", "dev-us-east4-postgresql-01"]
}

module "db_access_production_us" {
  source                   = "../../modules/db-access"
  project_id               = "rahul-production-us"
  ro_groups                = local.prod_us_ro_groups
  rw_groups                = local.prod_us_rw_groups
  db_writer_instance_names = ["mysql-prod", "postgres-prod"]
}

module "db_access_production_eu" {
  source                   = "../../modules/db-access"
  project_id               = "rahul-production-eu"
  ro_groups                = local.prod_eu_ro_groups
  rw_groups                = local.prod_eu_rw_groups
  db_writer_instance_names = ["mysql-prod", "postgres-prod"]
}

# Tooling Project (in staging folder)
module "rahul_tooling" {
  source             = "../../modules/gcp_project"
  name               = "rahul-tooling"
  project_id         = "rahul-tooling"
  billing_account_id = local.billing_account_id
  folder_id          = module.rahul_staging_folder.name

  iam_members_bindings = {
    "roles/viewer" = [local.softwareengineer_viewonly_gcp_group]
  }

  env_tag = "development"
}

# =============================================================================
# RAHUL-TOOLING WORKLOAD IDENTITY FEDERATION
# =============================================================================

# Enable required APIs for rahul-tooling project
resource "google_project_service" "rahul_tooling_apis" {
  for_each = toset([
    "aiplatform.googleapis.com",
    "cloudaicompanion.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "cloudtrace.googleapis.com",
    "iam.googleapis.com",
    "iamcredentials.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "sts.googleapis.com"
  ])

  project            = module.rahul_tooling.project_id
  service            = each.value
  disable_on_destroy = false
}

# Workload Identity Pool for GitHub Actions (Direct WIF)
resource "google_iam_workload_identity_pool" "rahul_tooling_github_pool" {
  project                   = module.rahul_tooling.project_id
  workload_identity_pool_id = "github-actions-direct-pool"
  display_name              = "GitHub Actions Pool"
  description               = "Direct Workload Identity Federation for GitHub Actions"
  disabled                  = false

  depends_on = [google_project_service.rahul_tooling_apis]
}

# OIDC Provider for GitHub Actions
resource "google_iam_workload_identity_pool_provider" "rahul_tooling_github_provider" {
  project                            = module.rahul_tooling.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.rahul_tooling_github_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-actions-provider"
  display_name                       = "GitHub Actions Provider"
  description                        = "OIDC provider for GitHub Actions"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_condition = "assertion.repository_owner == 'rahul'"
  attribute_mapping = {
    "google.subject"             = "assertion.sub"
    "attribute.actor"            = "assertion.actor"
    "attribute.repository"       = "assertion.repository"
    "attribute.repository_owner" = "assertion.repository_owner"
  }
}

# Service Account for Gemini CLI
resource "google_service_account" "rahul_tooling_gemini_cli_sa" {
  project      = module.rahul_tooling.project_id
  account_id   = "gemini-cli-sa"
  display_name = "Gemini CLI Service Account"
  description  = "Service account for Gemini CLI operations via GitHub Actions"
}

# IAM bindings for the service account
resource "google_project_iam_member" "rahul_tooling_gemini_cli_roles" {
  for_each = toset([
    "roles/cloudaicompanion.user",
    "roles/iam.serviceAccountTokenCreator",
    "roles/logging.logWriter",
    "roles/monitoring.editor",
    "roles/cloudtrace.agent",
    "roles/aiplatform.user"
  ])

  project = module.rahul_tooling.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.rahul_tooling_gemini_cli_sa.email}"
}

# Allow WIF pool to impersonate the service account
resource "google_service_account_iam_member" "rahul_tooling_gemini_cli_wif_user" {
  service_account_id = google_service_account.rahul_tooling_gemini_cli_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.rahul_tooling_github_pool.name}/attribute.repository_owner/rahul"
}

# Direct permissions to WIF pool
resource "google_project_iam_member" "rahul_tooling_wif_direct_permissions" {
  for_each = toset([
    "roles/logging.logWriter",
    "roles/monitoring.metricWriter",
    "roles/cloudtrace.agent",
    "roles/aiplatform.user"
  ])

  project = module.rahul_tooling.project_id
  role    = each.value
  member  = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.rahul_tooling_github_pool.name}/attribute.repository_owner/rahul"
}

# =============================================================================
# rahul-powered project. Used for firebase token generation.
# Plans to be switched to its respective projects after migration.
# =============================================================================

# Reference existing rahul-powered project
data "google_project" "rahul_powered" {
  project_id = "rahul-powered"
}

# IAM bindings for existing rahul-powered project
resource "google_project_iam_member" "rahul_powered_firebase_admin" {
  for_each = toset([
    "notifications-activity@rbn-development.iam.gserviceaccount.com",
    "notifications-announcement@rbn-development.iam.gserviceaccount.com",
    "notifications-space-events@rbn-development.iam.gserviceaccount.com",
    "notify-desk-checkin-reminders@rbn-development.iam.gserviceaccount.com",
    # Production US
    "notifications-activity-sa@rahul-production-us.iam.gserviceaccount.com",
    "notifications-announcement-sa@rahul-production-us.iam.gserviceaccount.com",
    "notifications-space-events@rahul-production-us.iam.gserviceaccount.com",
    "notify-desk-checkin-reminders@rahul-production-us.iam.gserviceaccount.com"
  ])

  project = data.google_project.rahul_powered.project_id
  role    = "roles/firebase.admin"
  member  = "serviceAccount:${each.value}"
}

resource "google_project_iam_member" "agentspace_users_group" {
  for_each = toset([
    local.agentspace_group,
    local.softwareengineer_viewonly_gcp_group
  ])
  project = data.google_project.rahul_powered.project_id
  role    = "roles/viewer"
  member  = each.value
}

# =============================================================================
# SANDBOX PROJECTS
# =============================================================================

module "rbn_sandbox" {
  source             = "../../modules/gcp_project"
  name               = "rbn-sandbox"
  project_id         = "rbn-sandbox"
  billing_account_id = local.billing_account_id
  folder_id          = module.sandbox_folder.name

  env_tag = "sandbox"
}


# =============================================================================
# RAHULCOMPLIANCE IAM RESOURCES
# =============================================================================


# Service Accounts
resource "google_service_account" "rahulcompliance_github_actions_oidc_sa" {
  project      = module.rahulcompliance.project_id
  account_id   = "github-actions-oidc-sa"
  display_name = "github-actions-oidc-sa"
}

resource "google_service_account" "rahulcompliance_datadog_sa" {
  project      = module.rahulcompliance.project_id
  account_id   = "datadog-sa"
  display_name = "datadog-sa"
}

resource "google_service_account" "rahulcompliance_datadog_sa_eu" {
  project      = module.rahulcompliance.project_id
  account_id   = "datadog-sa-eu"
  display_name = "datadog-sa-eu"
}

resource "google_service_account" "rahulcompliance_insights_gha_deployment_sa" {
  project      = module.rahulcompliance.project_id
  account_id   = "insights-gha-deployment-sa"
  display_name = "insights-gha-deployment-sa"
}

# Workload Identity Federation
resource "google_iam_workload_identity_pool" "rahulcompliance_github_actions_pool" {
  project                   = module.rahulcompliance.project_id
  workload_identity_pool_id = "github-actions-oidc-pool"
  display_name              = "github-actions-oidc-pool"
  description               = "Identity pool for GitHub Actions"
  disabled                  = false
}

resource "google_iam_workload_identity_pool_provider" "rahulcompliance_github_actions_oidc_provider" {
  project                            = module.rahulcompliance.project_id
  workload_identity_pool_id          = google_iam_workload_identity_pool.rahulcompliance_github_actions_pool.workload_identity_pool_id
  workload_identity_pool_provider_id = "github-actions-oidc-provider"
  display_name                       = "github-actions-oidc-provider"
  description                        = "GitHub Actions OIDC Provider"

  oidc {
    issuer_uri = "https://token.actions.githubusercontent.com"
  }

  attribute_condition = "attribute.org == \"rahul\""
  attribute_mapping = {
    "attribute.ref"        = "assertion.ref"
    "google.subject"       = "assertion.sub"
    "attribute.actor"      = "assertion.actor"
    "attribute.org"        = "assertion.repository_owner"
    "attribute.repository" = "assertion.repository"
  }
}

# Custom IAM Roles
resource "google_project_iam_custom_role" "rahulcompliance_workload_identity_pool_user" {
  project = module.rahulcompliance.project_id
  role_id = "WorkloadIdentityPoolUser"
  title   = "WorkloadIdentityPoolUser"
  permissions = [
    "iam.workloadIdentityPools.create",
    "iam.workloadIdentityPools.delete"
  ]
}

resource "google_organization_iam_custom_role" "rahulcompliance_insights_gha_deployment_sa_role" {
  org_id      = local.organization_id
  role_id     = "InsightsGhaDeploymentSaRole"
  title       = "Insights GHA Deployment SA Role"
  description = "Insights GHA Deployments"
  permissions = [
    "storage.buckets.list",
    "composer.environments.update",
    "composer.environments.executeAirflowCommand",
    "artifactregistry.tags.delete"
  ]
}

resource "google_organization_iam_custom_role" "iap_tunneling_role" {
  org_id      = local.organization_id
  role_id     = "IAPTunnelingRole"
  title       = "IAP Tunneling Role"
  description = "Allows IAP tunneling for secure access to private resources"
  permissions = [
    "compute.zones.list",
    "compute.projects.get",
    "compute.instances.get",
    "compute.instances.list",
    "compute.instances.osLogin",
    "compute.instances.setMetadata",
    "iap.tunnelInstances.accessViaIAP"
  ]
}

resource "google_organization_iam_custom_role" "cloud_scheduler_role" {
  org_id      = local.organization_id
  role_id     = "CloudSchedulerRole"
  title       = "Cloud Scheduler Role"
  description = "Allows management of Cloud Scheduler jobs and services"
  permissions = [
    "cloudscheduler.jobs.pause",
    "cloudscheduler.jobs.enable",
    "cloudscheduler.jobs.run",
    "cloudscheduler.jobs.update",
    "cloudscheduler.jobs.create",
    "serviceusage.services.get",
    "cloudscheduler.locations.list"
  ]
}
# Service Account IAM Bindings for IAP Tunneling to dev management vm service account
resource "google_service_account_iam_member" "rbn_development_dev_mgmt_sa_user" {
  service_account_id = "projects/rbn-development/serviceAccounts/dev-mgmt-sa@rbn-development.iam.gserviceaccount.com"
  role               = "roles/iam.serviceAccountUser"

  member = local.eng7_group
}

resource "google_service_account_iam_member" "rahulcompliance_github_actions_workload_identity_user" {
  service_account_id = google_service_account.rahulcompliance_github_actions_oidc_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.rahulcompliance_github_actions_pool.name}/attribute.org/rahul"
}

resource "google_service_account_iam_member" "rahulcompliance_insights_gha_workload_identity_user" {
  service_account_id = google_service_account.rahulcompliance_insights_gha_deployment_sa.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.rahulcompliance_github_actions_pool.name}/attribute.org/rahul"
}


