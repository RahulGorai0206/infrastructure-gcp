# ABOUTME: Variables file for monitoring-kafka-connect
# ABOUTME: Minimal variables required for provider configuration during resource removal

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where resources were created."
}

variable "cloudflare_api_token_secret_name" {
  type        = string
  description = "The name of the GCP Secret Manager secret containing the Cloudflare API token."
}

