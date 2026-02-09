resource "google_secret_manager_secret" "prod_us_retention_policy_enforcer_export_history_cron_prod_us" {
  project   = var.service_project_id
  secret_id = "prod_us_retention-policy-enforcer-export-history-cron-prod-us"

  labels = {
    environment = "prod-us"
    purpose     = "retention-policy-enforcer-export-history"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_retention_policy_enforcer_export_history_cron_prod_us_version" {
  secret      = google_secret_manager_secret.prod_us_retention_policy_enforcer_export_history_cron_prod_us.id
  secret_data = "{}"
}
