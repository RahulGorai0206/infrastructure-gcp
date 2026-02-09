/******************************************
  Module for IAM Service Accounts & Role Binding
 *****************************************/

module "service_accounts" {
  for_each             = var.service_account_configs
  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

# Resource for service account self-impersonation to allow it to generate its own short-lived credentials/tokens.
resource "google_service_account_iam_member" "sa_blob_signing_impersonation" {
  service_account_id = module.service_accounts["federation-ticket"].name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "serviceAccount:${module.service_accounts["federation-ticket"].email}"
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "bucket_bindings" {
  for_each = var.bucket_iam_binding
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts["federation-ticket"].email}"
  timeouts {
    create = "5m"
  }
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
  member    = "serviceAccount:${module.service_accounts["federation-ticket"].email}"
}
