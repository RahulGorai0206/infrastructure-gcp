# /******************************************
#   Module for IAM
#  *****************************************/

module "service_accounts" {
  for_each = var.service_account_configs

  source               = "../../../../modules/iam/service-account-new"
  project_id           = var.service_project_id
  service_account_name = each.value.service_account_name
}

# Create the missing dev-cf-sa service account that the Eventarc trigger expects
resource "google_service_account" "eventarc_trigger_sa" {
  account_id   = "dev-cf-sa"
  display_name = "Eventarc Trigger Service Account"
  project      = var.service_project_id
}

locals {
  # List of all members that require roles/run.invoker permissions
  invoker_members = [
    "serviceAccount:${module.service_accounts["email-sending-event-listener"].email}",
    "serviceAccount:${google_service_account.eventarc_trigger_sa.email}",
    "serviceAccount:service-828407182283@gcp-sa-eventarc.iam.gserviceaccount.com"
  ]

  # Create a flattened list of (service x member) pairs for for_each
  # Using module.cloud_run_v2_service instead of var.cloud_run_services to create an implicit dependency
  service_invokers = flatten([
    for service_key, service in module.cloud_run_v2_service : [
      for member in local.invoker_members : {
        service_name = service.name
        location     = service.location
        member       = member
      }
    ]
  ])
}

/******************************************
  Cloud Run IAM Policy
 *****************************************/

resource "google_cloud_run_v2_service_iam_member" "invokers" {
  for_each = {
    for entry in local.service_invokers : "${entry.service_name}-${entry.member}" => entry
  }

  project  = var.service_project_id
  location = each.value.location
  name     = each.value.service_name
  role     = "roles/run.invoker"
  member   = each.value.member
}

/******************************************
  GCS Bucket IAM Policy
 *****************************************/
resource "google_storage_bucket_iam_member" "member" {
  for_each = var.bucket_iam_binding
  bucket   = each.value.bucket
  role     = each.value.role
  member   = "serviceAccount:${module.service_accounts.email-sending-event-listener.email}"
  timeouts {
    create = "5m"
  }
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
  member  = "serviceAccount:${module.service_accounts.email-sending-event-listener.email}"
}

# Resource to create IAM bindings for Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.email-sending-event-listener.email}"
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
  member    = "serviceAccount:${module.service_accounts.email-sending-event-listener.email}"
}
