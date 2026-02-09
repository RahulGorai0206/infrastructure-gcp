resource "google_secret_manager_secret" "prod_us_federation_draft_mysql_ro" {
  project   = var.service_project_id
  secret_id = "prod_us_federation-draft-mysql-ro"

  labels = {
    environment = "prod-us"
    purpose     = "federation-draft"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_federation_draft_mysql_ro_version" {
  secret      = google_secret_manager_secret.prod_us_federation_draft_mysql_ro.id
  secret_data = "{}"
}
