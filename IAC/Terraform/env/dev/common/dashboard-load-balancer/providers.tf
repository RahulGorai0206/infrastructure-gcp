provider "google" {
  project = var.host_project_id
}

provider "cloudflare" {
  # The Cloudflare API token should be configured in your environment,
  # for example, by setting the CLOUDFLARE_API_TOKEN environment variable.
}
