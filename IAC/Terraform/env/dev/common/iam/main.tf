/******************************************
  Module for GKE
 *****************************************/
module "service_account_gke" {
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.project_id
  service_account_name = var.service_account_gke["service_account"]
}
module "member_roles_gke" {
  source                  = "../../../../modules/iam/member-iam"
  service_account_address = module.service_account_gke.email
  project                 = var.project_id
  project_roles           = ["roles/container.defaultNodeServiceAccount", "roles/artifactregistry.reader", "roles/container.developer", "roles/logging.logWriter", "roles/secretmanager.secretAccessor", "roles/iam.serviceAccountUser", "roles/iam.workloadIdentityUser", "roles/managedkafka.client"]
}

/******************************************
  Module for Management VM
 *****************************************/
module "service_account_mgmt" {
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.project_id
  service_account_name = var.service_account_mgmt["service_account"]
}
module "member_roles_mgmt" {
  source                  = "../../../../modules/iam/member-iam"
  service_account_address = module.service_account_mgmt.email
  project                 = var.project_id
  project_roles           = ["roles/compute.admin", "roles/iam.serviceAccountUser", "roles/artifactregistry.reader", "roles/container.developer", "roles/cloudsql.admin", "roles/redis.admin", "roles/datamigration.admin", "roles/pubsub.viewer", "roles/pubsub.publisher", "roles/pubsub.subscriber", "roles/managedkafka.client"]
}

/******************************************
  Module for PostgreSQL VM
 *****************************************/
module "service_account_postgre" {
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.project_id
  service_account_name = var.service_account_postgre["service_account"]
}

module "member_roles_postgre" {
  source                  = "../../../../modules/iam/member-iam"
  service_account_address = module.service_account_postgre.email
  project                 = var.project_id
  project_roles           = ["roles/compute.admin", "roles/iam.serviceAccountUser"]
}

/******************************************
  Module for Audit SA
 *****************************************/

module "member_roles_audit" {
  source                  = "../../../../modules/iam/member-iam"
  service_account_address = "auditor-pr-04788-sa@gcp-auditor.iam.gserviceaccount.com" // Just for auditing purpose for Searce's side. It will be removed after handover
  project                 = var.project_id
  project_roles           = ["roles/cloudsql.viewer", "roles/storage.objectViewer", "roles/compute.viewer", "roles/iam.securityReviewer", "roles/cloudfunctions.viewer", "roles/run.viewer"]
}

/******************************************
  Module for Applications
 *****************************************/

module "custom_roles" {
  for_each = {
    for key, config in var.service_account_configs : key => config if config.custom_role_id != null
  }
  source      = "../../../../modules/iam/custom-role"
  project     = var.project_id
  role_id     = each.value.custom_role_id
  permissions = each.value.custom_role_permissions
}

module "service_accounts" {
  for_each = var.service_account_configs

  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.project_id
  service_account_name = each.value.service_account_name
}

module "member_roles" {
  for_each = var.service_account_configs

  source                  = "../../../../modules/iam/member-iam"
  project                 = var.project_id
  service_account_address = module.service_accounts[each.key].email
  project_roles           = each.value.project_level_roles
}

module "github_cicd_custom_roles" {
  source      = "../../../../modules/iam/custom-role"
  project     = var.project_id
  role_id     = "github_cicd_role"
  permissions = ["cloudbuild.builds.create", "run.services.update", "run.services.get", "storage.buckets.list", "storage.buckets.get", "serviceusage.services.use", "run.jobs.get", "run.jobs.update", "run.jobs.run", "run.operations.get", "run.executions.get"]
}

/******************************************
  Module for External Service Accounts
 *****************************************/

module "external_service_account_roles" {
  for_each = var.external_service_accounts

  source                  = "../../../../modules/iam/member-iam"
  project                 = var.project_id
  service_account_address = each.value.service_account_email
  project_roles           = each.value.project_level_roles
}

module "member_roles_workload_identity_federation" {
  source                = "../../../../modules/iam/member-iam"
  principal_set_address = "iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/github/attribute.repository_owner/rahul"
  project               = var.project_id
  project_roles         = ["roles/artifactregistry.writer", "projects/rbn-development/roles/github_cicd_role", "roles/dataflow.developer", "roles/iam.serviceAccountUser", "roles/storage.objectAdmin"]
  depends_on            = [module.github_cicd_custom_roles]
}
