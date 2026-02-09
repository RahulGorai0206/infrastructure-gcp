# ------------------------------------------------------------------
# Terraform for federation-custom-resource-internal-rest DNS record creation on cloudflare.
# ------------------------------------------------------------------

# Create CNAME records for certificate manager DNS authorization validation
data "google_secret_manager_secret_version" "cloudflare_api_token" {
  secret  = var.cloudflare_api_token_secret_name
  version = "latest"
  project = var.service_project_id
}
