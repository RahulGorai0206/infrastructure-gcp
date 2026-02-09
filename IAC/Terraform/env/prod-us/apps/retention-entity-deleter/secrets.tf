resource "google_secret_manager_secret" "prod_us_retention_entity_deleter_mysql_rw" {
  project   = var.service_project_id
  secret_id = "prod_us_retention-entity-deleter_mysql-rw"

  labels = {
    environment = "prod-us"
    purpose     = "retention-entity-deleter"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_retention_entity_deleter_mysql_rw" {
  secret      = google_secret_manager_secret.prod_us_retention_entity_deleter_mysql_rw.id
  secret_data = "{}"
}
