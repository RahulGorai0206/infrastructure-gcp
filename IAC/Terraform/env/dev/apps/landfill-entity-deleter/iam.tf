/******************************************
 Module for IAM
 *****************************************/

module "service_accounts" {
  for_each = var.service_account_configs

  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}


/******************************************
 GCP Pub/Sub IAM Policy
 *****************************************/

# Resource to create IAM bindings for Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "subscription_member" {
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts["landfill-entity-deleter"].email}"
}

/******************************************
 Secrets IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts["landfill-entity-deleter"].email}"
}

/******************************************
 GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "bucket_member" {
  for_each = var.bucket_iam_binding
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts["landfill-entity-deleter"].email}"
}
