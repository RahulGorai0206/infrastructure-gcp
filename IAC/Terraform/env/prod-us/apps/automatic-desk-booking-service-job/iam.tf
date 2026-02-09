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
  # Iterates over the 'secret_iam_bindings' map
  for_each = var.secret_iam_bindings

  project   = var.service_project_id
  secret_id = each.value.secret_name
  role      = each.value.role
  member    = "serviceAccount:${module.service_accounts["auto-desk-book-schedule-jb-prd"].email}"
}

# Allow the scheduler job service account to publish autobooking events
resource "google_pubsub_topic_iam_member" "auto_desk_booking_scheduler_pub" {
  project = var.service_project_id
  topic   = "automatic-desk-booking-service-queue-production"
  role    = "roles/pubsub.publisher"
  member  = "serviceAccount:${module.service_accounts["auto-desk-book-schedule-jb-prd"].email}"
}
