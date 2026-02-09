
data "google_project" "project" {
  project_id = var.service_project_id
}

/******************************************
  Module for IAM Service Accounts creation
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
  Secrets IAM Policy
 *****************************************/
resource "google_secret_manager_secret_iam_member" "secret_bindings" {
  # Iterates over the 'secret_iam_bindings' map
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts.badge-presence-collector-worker.email}"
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
  member  = "serviceAccount:${module.service_accounts.badge-presence-collector-worker.email}"

  depends_on = [module.pubsub]
}

# Resource to create IAM bindings for Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_bindings.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.badge-presence-collector-worker.email}"

  depends_on = [module.pubsub]
}

# Permission for Pub/Sub Service Agent to publish to DLQ
resource "google_pubsub_topic_iam_member" "p4sa_dlq_binding" {
  project = var.service_project_id
  topic   = "visit-events-production-dlq"
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:service-${data.google_project.project.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}
