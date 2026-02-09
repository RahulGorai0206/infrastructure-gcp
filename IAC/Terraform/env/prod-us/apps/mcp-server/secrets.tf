resource "google_secret_manager_secret" "prod_us_mcp_server" {
  project   = var.service_project_id
  secret_id = "prod_us_mcp-server"

  labels = {
    environment = "prod-us"
    purpose     = "mcp-server"
  }

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "prod_us_mcp_server" {
  secret      = google_secret_manager_secret.prod_us_mcp_server.id
  secret_data = "{}"
}
