provider "google" {
  project = var.host_project_id
  region  = "us-east4"
}

provider "google" {
  alias   = "service_project"
  project = var.service_project_id
  region  = "us-east4"
}

data "google_secret_manager_secret_version" "cloudflare_api_token" {
  provider = google.service_project
  project  = var.service_project_id
  secret   = var.cloudflare_api_token_secret_name
}

provider "cloudflare" {
  api_token = data.google_secret_manager_secret_version.cloudflare_api_token.secret_data
}
