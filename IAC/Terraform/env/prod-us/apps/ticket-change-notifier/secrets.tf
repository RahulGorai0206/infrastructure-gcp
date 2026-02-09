resource "google_secret_manager_secret" "prod_us_ticket_change_notifier_mysql_ro" {
  project   = var.service_project_id
  secret_id = "prod_us_ticket-change-notifier-mysql-ro"

  labels = {
    environment = "prod-us"
    purpose     = "ticket-change-notifier"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_ticket_change_notifier_mysql_ro_version" {
  secret      = google_secret_manager_secret.prod_us_ticket_change_notifier_mysql_ro.id
  secret_data = "{}"
}
