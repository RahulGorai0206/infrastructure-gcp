variable "host_project_id" {
  description = "The project ID of the host project where the load balancer and certificates will be created."
  type        = string
}

variable "service_project_id" {
  description = "The project ID of the service project where backends and the Cloudflare API secret reside."
  type        = string
}

variable "domains" {
  description = "A list of all domain names that the load balancer's host rules will match."
  type        = list(string)
}

variable "dns_a_record_domains" {
  description = "A list of domains for which to create DNS A records pointing to the load balancer. If empty or null, it will default to the value of var.domains."
  type        = list(string)
  default     = null
}

variable "default_service_key" {
  description = "The key from the `backend_services` map that should be used as the default backend for requests that don't match any other rules."
  type        = string
}

# --- Component Naming ---

variable "address_name" {
  description = "Name for the google_compute_global_address resource."
  type        = string
}

variable "url_map_name" {
  description = "Name for the google_compute_url_map resource."
  type        = string
}

variable "path_matcher_name" {
  description = "Name for the path_matcher within the URL map."
  type        = string
}

variable "target_https_proxy_name" {
  description = "Name for the google_compute_target_https_proxy resource."
  type        = string
}

variable "forwarding_rule_name" {
  description = "Name for the google_compute_global_forwarding_rule resource."
  type        = string
}

# --- Certificate Management ---

variable "certificate_map_name" {
  description = "A unique name for the google_certificate_manager_certificate_map resource."
  type        = string
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret in Google Secret Manager containing the Cloudflare API token, used for DNS-01 challenge validation."
  type        = string
}

variable "managed_certificates" {
  description = "A map of Google-managed certificates to create. The key of the map will be used as the certificate resource name."
  type = map(object({
    domain_name = string
    description = string
    zone_id     = string
  }))
  default = {}
}

variable "certificate_location" {
  description = "The GCP region for the Certificate Manager resources."
  type        = string
  default     = "global"
}

variable "certificate_description" {
  description = "A description for the managed SSL certificate."
  type        = string
  default     = "Google-managed certificate for the load balancer."
}

# --- Backend Configuration ---

variable "backend_buckets" {
  description = "A map of backend buckets to create. The key is a logical name for the bucket backend."
  type = map(object({
    bucket_name     = string
    gcs_bucket_name = string
    description     = optional(string, "Backend bucket.")
    route_rules = list(object({
      priority     = number
      paths        = list(string)
      path_rewrite = optional(string)
    }))
  }))
  default = {}
}

variable "backend_services" {
  description = "A map of backend services to attach. The key is a logical name for the service backend."
  type = map(object({
    service_name = string
    neg_name     = string
    neg_region   = string
    log_config = optional(object({
      enable      = optional(bool, false)
      sample_rate = optional(number, 1.0)
    }))
    route_rules = list(object({
      priority     = number
      paths        = list(string)
      path_rewrite = optional(string)
    }))
  }))
  default = {}
}
