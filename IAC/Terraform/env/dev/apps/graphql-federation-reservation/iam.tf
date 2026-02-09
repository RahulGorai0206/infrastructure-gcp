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
  member    = "serviceAccount:${module.service_accounts[each.value.service_account_key].email}"
}

/******************************************
  GCP Pub/Sub IAM Policy
 *****************************************/
# Resource to create IAM bindings for graphql-federation-reservation Pub/Sub Topics
resource "google_pubsub_topic_iam_member" "reservation_topic_binding" {
  # Iterates over the 'topic_bindings' map
  for_each = var.pubsub_iam_configurations.graphql-federation-reservation.topic_bindings

  project = var.service_project_id
  topic   = each.value.topic_name
  role    = each.value.role
  member  = "serviceAccount:${module.service_accounts.graphql-federation-reservation.email}"
}

# Resource to create IAM bindings for graphql-federation-reservation Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "reservation_subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_configurations.graphql-federation-reservation.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.graphql-federation-reservation.email}"
}

# Resource to create IAM bindings for activity-create-batch-cron Pub/Sub Topics
resource "google_pubsub_topic_iam_member" "activity_cron_topic_bindings" {
  # Convert the list back to a map for for_each
  for_each = { for item in local.activity_cron_topic_iam_bindings : item.id => item }

  project = var.service_project_id
  topic   = each.value.topic
  role    = each.value.role
  member  = each.value.member
}

# Resource to create IAM bindings for activity-reminder-batch-cron Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "activity_cron_subscription_bindings" {
  # Convert the list back to a map for for_each
  for_each = { for item in local.activity_cron_subscription_iam_bindings : item.id => item }

  project      = var.service_project_id
  subscription = each.value.subscription
  role         = each.value.role
  member       = each.value.member
}

# Resource to create IAM bindings for reservation-user-favorites-batch-cron Pub/Sub Subscriptions
resource "google_pubsub_subscription_iam_member" "user_user_favorites_subscription_bindings" {
  # Iterates over the 'subscription_bindings' map
  for_each = var.pubsub_iam_configurations.user_favorites.subscription_bindings

  project      = var.service_project_id
  subscription = each.value.subscription_name
  role         = each.value.role
  member       = "serviceAccount:${module.service_accounts.reservation-user-favorites-batch-cron.email}"
}
