provider "google" {}

data "google_secret_manager_secret_version" "cloudflare_api_token" {
  secret  = "dev-cloudflare-api-key-secret"
  project = "rbn-development"
  version = "latest"
}

provider "cloudflare" {
  api_token = data.google_secret_manager_secret_version.cloudflare_api_token.secret_data
}
