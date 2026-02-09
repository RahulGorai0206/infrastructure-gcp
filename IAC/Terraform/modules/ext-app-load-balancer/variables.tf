variable "host_project_id" {
  description = "The project ID of the host project where the load balancer frontend is created."
  type        = string
}

variable "service_project_id" {
  description = "The project ID where backends and secrets reside."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "The default Cloudflare Zone ID to use if a per-certificate zone_id is not specified."
  type        = string
  default     = null
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret in Google Secret Manager containing the Cloudflare API token."
  type        = string
}

variable "cloudflare_api_token_secret_version" {
  description = "The version of the Cloudflare API token secret to fetch. Defaults to 'latest'."
  type        = string
  default     = "latest"
}

variable "prefix" {
  description = "An optional prefix used for all resources, e.g., 'prod-eu'."
  type        = string
  default     = null
}

variable "name" {
  description = "The optional core name of the service, e.g., 'action-service'."
  type        = string
  default     = null
}

variable "certificate_name" {
  description = "Optional base name for the certificate map. If not provided, it is derived from the key of the single entry in `managed_certificates`."
  type        = string
  default     = null
  validation {
    condition     = var.certificate_name != null || length(var.managed_certificates) <= 1
    error_message = "If `certificate_name` is not set, `managed_certificates` must contain exactly one entry."
  }
}

variable "managed_certificates" {
  description = "A map of certificate configurations. The key of the map becomes the certificate's name in GCP."
  type = map(object({
    domain_name                         = string
    description                         = optional(string, "Google-managed SSL certificate")
    create_dns_record                   = bool
    create_validation_record            = bool
    create_cloudflare_validation_record = optional(bool, true)
    zone_id                             = optional(string)
    map_entry_name                      = optional(string)
  }))
  default = {}
}

variable "certificate_location" {
  description = "The GCP region for the Certificate Manager resources (e.g., 'global')."
  type        = string
  default     = "global"
}

variable "default_service_key" {
  description = "The key from the `backend_services` map that should be used as the default backend."
  type        = string
}

variable "backend_buckets" {
  description = "A map of backend buckets to create. Each route rule can optionally include `path_rewrite` or `path_template_rewrite` for URL rewriting."
  type = map(object({
    bucket_name     = string
    gcs_bucket_name = string
    description     = optional(string)
    route_rules = list(object({
      priority              = number
      paths                 = list(string)
      match_mode            = optional(string)
      path_rewrite          = optional(string)
      path_template_rewrite = optional(string)
    }))
  }))
  default = {}
}

variable "backend_services" {
  description = "A map of backend services to attach."
  type        = any
  default     = {}
}

variable "address_name" {
  description = "Optional explicit name for the google_compute_global_address resource. If not provided, it is generated from prefix and name."
  type        = string
  default     = null
}

variable "url_map_name" {
  description = "Optional explicit name for the google_compute_url_map resource. If not provided, it is generated from prefix and name."
  type        = string
  default     = null
}

variable "path_matcher_name" {
  description = "Optional explicit name for the path_matcher within the URL map. If not provided, it is generated from prefix and name."
  type        = string
  default     = null
}

variable "target_https_proxy_name" {
  description = "Optional explicit name for the google_compute_target_https_proxy resource. If not provided, it is generated from prefix and name."
  type        = string
  default     = null
}

variable "forwarding_rule_name" {
  description = "Optional explicit name for the google_compute_global_forwarding_rule resource. If not provided, it is generated from prefix and name."
  type        = string
  default     = null
}