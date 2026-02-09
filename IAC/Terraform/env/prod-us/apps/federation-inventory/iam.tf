/******************************************
  Module for IAM
 *****************************************/
module "service_accounts" {
  for_each = var.service_account_configs

  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

resource "google_pubsub_topic_iam_member" "binding" {
  for_each = toset(var.topic_iam_configs)

  project = var.service_project_id
  topic   = each.value
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${module.service_accounts["federation-inventory"].email}"
}

resource "google_storage_bucket_iam_member" "binding" {
  for_each = toset(var.gcs_iam_configs)

  bucket = each.value
  role   = "roles/storage.objectUser"
  member = "serviceAccount:${module.service_accounts["federation-inventory"].email}"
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
  member    = "serviceAccount:${module.service_accounts["federation-inventory"].email}"
}
