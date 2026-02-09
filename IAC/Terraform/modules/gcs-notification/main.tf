resource "google_storage_notification" "notification" {
  bucket            = var.bucket_name
  payload_format    = var.payload_format
  topic             = "projects/${var.project_id}/topics/${var.pubsub_topic_name}"
  event_types       = var.event_types
  custom_attributes = var.custom_attributes
  depends_on        = [google_pubsub_topic_iam_binding.binding]

  lifecycle {
    ignore_changes = [custom_attributes]
  }
}

// Enable notifications by giving the correct IAM permission to the unique service account.

data "google_storage_project_service_account" "gcs_account" {
  project = var.project_id
}

resource "google_pubsub_topic_iam_binding" "binding" {
  topic   = "projects/${var.project_id}/topics/${var.pubsub_topic_name}"
  role    = "roles/pubsub.publisher"
  members = ["serviceAccount:${data.google_storage_project_service_account.gcs_account.email_address}"]
}
