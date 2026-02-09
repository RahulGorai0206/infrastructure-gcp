/******************************************
  Module for IAM Service Accounts creation
 *****************************************/

module "service_accounts" {
  for_each             = var.service_account_configs
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

/******************************************
  Secrets IAM Policy
 *****************************************/

resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts["atlas-service"].email}"
}

/******************************************
  GCP Pub/Sub IAM Policy
 *****************************************/

resource "google_pubsub_topic_iam_member" "member" {
  for_each = var.pubsub_iam_bindings.topic_bindings

  project = var.service_project_id
  topic   = each.value.topic_name
  role    = each.value.role
  member  = "serviceAccount:${module.service_accounts["atlas-service"].email}"
}

resource "google_pubsub_subscription_iam_member" "subscription_bindings" {
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts["atlas-service"].email}"
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "member" {
  for_each = var.bucket_iam_binding
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts["atlas-service"].email}"
  timeouts {
    create = "5m"
  }
}
