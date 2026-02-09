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
  Cloud Run IAM Policy
 *****************************************/

resource "google_cloud_run_v2_service_iam_member" "binding" {
  for_each = {
    for service in var.cloud_run_services : service.service_name => service
  }

  project    = var.service_project_id
  location   = each.value.location
  name       = each.value.service_name
  role       = "roles/run.invoker"
  member     = "serviceAccount:${module.service_accounts["google-work-location-google-webhook-lambda-staging"].email}"
  depends_on = [module.cloud_run_v2_service]
}

/******************************************
  Secret Manager IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "binding" {
  for_each = toset(var.secret_iam_configs)

  project   = var.service_project_id
  secret_id = each.value
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${module.service_accounts["google-work-location-google-webhook-lambda-staging"].email}"
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "binding" {
  for_each = toset(var.gcs_iam_configs)

  bucket = each.value
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${module.service_accounts["google-work-location-google-webhook-lambda-staging"].email}"
}

/******************************************
  PubSub IAM Policy
 *****************************************/
resource "google_pubsub_topic_iam_member" "binding" {
  for_each = toset(var.topic_iam_configs)

  project = var.service_project_id
  topic   = each.value
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${module.service_accounts["google-work-location-google-webhook-lambda-staging"].email}"
}
