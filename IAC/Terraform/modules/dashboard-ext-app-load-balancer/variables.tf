variable "host_project_id" {
  description = "The project ID of the host project in a Shared VPC setup."
  type        = string
}

variable "service_project_id" {
  description = "The project ID of the service project where backends reside."
  type        = string
}

variable "host_rule_domains" {
  description = "A list of domains for the URL map's host rule. If not provided, it defaults to `var.domains`."
  type        = list(string)
  default     = []
}

variable "domains" {
  description = "A list of domain names for the load balancer's certificate and host rules."
  type        = list(string)
}

variable "dns_a_record_domains" {
  description = "A list of domains for which to create DNS A records pointing to the load balancer. If empty or null, it will default to the value of var.domains for backward compatibility."
  type        = list(string)
  default     = null
}

variable "dns_authorization_names" {
  description = "An optional map of domain names to custom names for the google_certificate_manager_dns_authorization resource. If a domain is not in this map or the value is null, a default name will be generated."
  type        = map(string)
  default     = {}
}

variable "default_service_key" {
  description = "The key from the `backend_services` map that should be used as the default backend."
  type        = string
}

variable "address_name" {
  description = "Name for the google_compute_global_address resource."
  type        = string
}
variable "certificate_name" {
  description = "Name for the google_certificate_manager_certificate resource. Used for single-certificate mode."
  type        = string
  default     = null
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

variable "cloudflare_zone_id" {
  description = "The Zone ID of the domain in Cloudflare. Used for single-certificate mode."
  type        = string
  default     = null
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret in Google Secret Manager containing the Cloudflare API token."
  type        = string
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

variable "certificate_map_name" {
  description = "Name for the google_certificate_manager_certificate_map resource. If not provided, a name will be derived from `certificate_name`."
  type        = string
  default     = null
}

variable "managed_certificates" {
  description = "A map of Google-managed certificates to create. If this variable is provided (not empty), the module will create multiple certificates and ignore the single-certificate variables."
  type = map(object({
    domain_name            = string
    description            = string
    zone_id                = string
    dns_authorization_name = optional(string)
  }))
  default = {}
}

