/******************************************
  Module for IAM
 *****************************************/

# module "custom_roles" {
#   for_each = {
#     for key, config in var.service_account_configs : key => config if config.custom_role_id != null
#   }
#   source      = "../../../../modules/iam/custom-role"
#   project     = var.service_project_id
#   role_id     = each.value.custom_role_id
#   permissions = each.value.custom_role_permissions
# }

module "service_accounts" {
  for_each = var.service_account_configs

  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

# module "member_roles" {
#   for_each = var.service_account_configs

#   source                  = "../../../../modules/iam/member-iam"
#   project                 = var.service_project_id
#   service_account_address = module.service_accounts[each.key].email
#   project_roles           = each.value.project_level_roles
# }

/******************************************
  Secrets IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  # Iterates over the 'secret_iam_bindings' map
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts.graphql-federation-user.email}"
}

/******************************************
  GCP Pub/Sub IAM Policy
 *****************************************/
# Resource to create IAM bindings for Pub/Sub Topics
resource "google_pubsub_topic_iam_member" "member" {
  # Iterates over the 'topic_bindings' map
  for_each = var.pubsub_iam_bindings.topic_bindings

  project = var.service_project_id
  topic   = each.value.topic_name
  role    = each.value.role
  member  = "serviceAccount:${module.service_accounts.graphql-federation-user.email}"
}

