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
  depends_on              = [module.custom_roles, module.service_accounts]
}

module "github_cicd_custom_roles" {
  source      = "../../../../modules/iam/custom-role"
  project     = var.project_id
  role_id     = "github_cicd_role"
  permissions = ["cloudbuild.builds.create", "run.services.update", "run.services.get", "storage.buckets.list", "storage.buckets.get", "serviceusage.services.use", "run.jobs.get", "run.jobs.update", "run.jobs.run", "run.operations.get", "run.executions.get"]
}

resource "google_project_iam_member" "sa_roles" {
  # Iterate over the list of roles inside the object variable
  for_each = toset(var.github_sa_iam.iam_roles)

  project    = var.project_id
  role       = each.key
  member     = "serviceAccount:${var.github_sa_iam.service_account_email}"
  depends_on = [module.github_cicd_custom_roles]
}
# tflint-ignore: google_project_iam_member_invalid_member
module "member_roles_workload_identity_federation" {
  source                = "../../../../modules/iam/member-iam"
  principal_set_address = "iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/github/attribute.repository_owner/rahul"
  project               = var.project_id
  project_roles         = ["roles/artifactregistry.writer", "projects/rahul-production-us/roles/github_cicd_role", "roles/dataflow.developer", "roles/iam.serviceAccountUser", "roles/storage.objectAdmin"]
  depends_on            = [module.github_cicd_custom_roles]
}
