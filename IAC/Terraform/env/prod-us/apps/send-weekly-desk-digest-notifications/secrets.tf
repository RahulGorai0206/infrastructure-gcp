resource "google_secret_manager_secret" "prod_us_automatic_desk_booking_service_cron_weekly_desk_digest_notification_job" {
  project   = var.service_project_id
  secret_id = "prod_us_automatic-desk-booking-service_cron_weekly-desk-digest-notification-job"

  labels = {
    environment = "prod-us"
    purpose     = "send-weekly-desk-digest-notifications"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_automatic_desk_booking_service_cron_weekly_desk_digest_notification_job_version" {
  secret      = google_secret_manager_secret.prod_us_automatic_desk_booking_service_cron_weekly_desk_digest_notification_job.id
  secret_data = "{}"
}
