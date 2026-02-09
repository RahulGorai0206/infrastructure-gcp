resource "google_secret_manager_secret" "prod_us_weeklydigest" {
  project   = var.service_project_id
  secret_id = "prod_us_weeklydigest"

  labels = {
    environment = "prod-us"
    purpose     = "weekly-digest-handler-prod"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_weeklydigest" {
  secret      = google_secret_manager_secret.prod_us_weeklydigest.id
  secret_data = "{}"
}
