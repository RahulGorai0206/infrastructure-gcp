/******************************************
  Module for IAM Service Accounts & Role Binding
 *****************************************/

module "service_accounts" {
  for_each             = var.service_account_configs
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

module "project_iam_member" {
  for_each = var.service_account_configs

  source                  = "../../../../modules/iam/member-iam"
  project                 = var.service_project_id
  service_account_address = module.service_accounts[each.key].email
  project_roles           = each.value.project_level_roles
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "bucket_iam_bindings" {
  for_each = var.bucket_iam_binding
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts.export-generator.email}"
  timeouts {
    create = "5m"
  }
}

/******************************************
  GCP Pub/Sub IAM Policy
 *****************************************/
# Resource to create IAM bindings for Pub/Sub Topics
resource "google_pubsub_topic_iam_member" "topic_bindings" {
  # Iterates over the 'topic_bindings' map
  for_each = var.pubsub_iam_bindings.topic_bindings

  project = var.service_project_id
  topic   = each.value.topic_name
  role    = each.value.role
  member  = "serviceAccount:${module.service_accounts.export-generator.email}"
}

# Resource to create IAM bindings for Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.export-generator.email}"
}

/******************************************
  Secrets IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  # Iterates over the 'secret_iam_bindings' map
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts.export-generator.email}"
}
