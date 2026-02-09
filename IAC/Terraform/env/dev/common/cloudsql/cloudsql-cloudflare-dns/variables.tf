variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "cloudflare_api_token_secret_name" {
  type        = string
  sensitive   = true
  description = "The name of the GCP Secret Manager secret containing the Cloudflare API token."
}

variable "cloudsql_a_records" {
  description = "DNS A records to create in Cloudflare for DBs"
  type = list(object({
    domain_name = string
    ip_address  = string
    ttl         = number
    proxied     = bool
  }))
}

variable "backend_state_bucket" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "mysql_state_prefix" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "postgresql_state_prefix" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}