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
    domain_name              = string
    description              = optional(string, "Google-managed SSL certificate")
    create_dns_record        = bool
    create_validation_record = bool
    zone_id                  = optional(string)
    map_entry_name           = optional(string)
  }))
  default = {}
}

variable "certificate_location" {
  description = "The GCP region for the Certificate Manager resources (e.g., 'global')."
  type        = string
  default     = "global"
}

variable "default_custom_response_headers" {
  description = "A default list of custom response headers to apply to all backends."
  type        = list(string)
  default     = []
}

variable "default_service_key" {
  description = "The key from the `backend_services` map that should be used as the default backend."
  type        = string
}

variable "backend_buckets" {
  description = "A map of backend buckets to create."
  type = map(object({
    bucket_name             = string
    gcs_bucket_name         = string
    description             = optional(string)
    custom_response_headers = optional(list(string))
    route_rules = optional(list(object({
      priority = number
      paths    = list(string)
      weighted_backends = optional(list(object({
        backend_key = string
        weight      = number
      })))
      url_rewrite = optional(object({
        path_prefix_rewrite = optional(string)
        host_rewrite        = optional(string)
      }))
    })), [])
  }))
  default = {}
}

variable "backend_services" {
  description = "A map of backend services to attach."
  type = map(object({
    service_name            = string
    neg_name                = string
    neg_region              = string
    custom_response_headers = optional(list(string))
    log_config = optional(object({
      enable      = optional(bool, false)
      sample_rate = optional(number, 1.0)
    }))
    route_rules = optional(list(object({
      priority = number
      paths    = list(string)
      weighted_backends = optional(list(object({
        backend_key = string
        weight      = number
      })))
      url_rewrite = optional(object({
        path_prefix_rewrite = optional(string)
        host_rewrite        = optional(string)
      }))
    })), [])
    iap = optional(object({
      enabled              = optional(bool, false)
      oauth2_client_id     = optional(string, null)
      oauth2_client_secret = optional(string, null)
    }), null)
  }))
  default = {}
}

variable "default_bucket_key" {
  type    = string
  default = null
}

variable "address_name" {
  description = "Optional explicit name for the google_compute_global_address resource."
  type        = string
  default     = null
}

variable "url_map_name" {
  description = "Optional explicit name for the google_compute_url_map resource."
  type        = string
  default     = null
}

variable "path_matcher_name" {
  description = "Optional explicit name for the path_matcher within the URL map."
  type        = string
  default     = null
}

variable "target_https_proxy_name" {
  description = "Optional explicit name for the google_compute_target_https_proxy resource."
  type        = string
  default     = null
}

variable "forwarding_rule_name" {
  description = "Optional explicit name for the google_compute_global_forwarding_rule resource."
  type        = string
  default     = null
}

variable "enable_http" {
  description = "Set to true to enable HTTP listener on port 80."
  type        = bool
  default     = false
}