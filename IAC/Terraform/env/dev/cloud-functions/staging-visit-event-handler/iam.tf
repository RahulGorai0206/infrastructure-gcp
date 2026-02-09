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
  Cloud Functions IAM Policy
 *****************************************/
resource "google_cloud_run_v2_service_iam_member" "member1" {
  for_each = {
    for service in var.cloud_run_services : service.service_name => service
  }

  project    = var.service_project_id
  location   = each.value.location
  name       = each.value.service_name
  role       = "roles/run.invoker"
  member     = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
  depends_on = [module.cloud_run_v2_service]
}


resource "google_project_iam_member" "metric_writer_binding" {
  project = "rbn-development"
  role    = "roles/monitoring.metricWriter"
  member  = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "member" {
  for_each = var.bucket_iam_bindings
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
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
  member  = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
}


# Resource to create IAM bindings for Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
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
  member    = "serviceAccount:${module.service_accounts.staging-visit-event-handler.email}"
}