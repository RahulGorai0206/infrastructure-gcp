resource "google_secret_manager_secret" "prod_us_federationreservation" {
  project   = var.service_project_id
  secret_id = "prod_us_federationreservation"

  labels = {
    environment = "prod-us"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_federationreservation" {
  secret      = google_secret_manager_secret.prod_us_federationreservation.id
  secret_data = "{}"
}
