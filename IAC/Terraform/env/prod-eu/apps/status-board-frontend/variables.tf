variable "host_project_id" {
  description = "The project ID of the host project."
  type        = string
}

variable "service_project_id" {
  description = "The project ID where backends and secrets reside."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "The Cloudflare Zone ID."
  type        = string
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret containing the Cloudflare API token."
  type        = string
}

variable "certificate_name" {
  description = "Base name for the certificate map."
  type        = string
  default     = null
}

variable "managed_certificates" {
  description = "A map of certificate configurations."
  type        = any
}

variable "default_service_key" {
  description = "The key for the default backend service."
  type        = string
  default     = null
}

variable "default_bucket_key" {
  description = "The key for the default backend bucket."
  type        = string
  default     = null
}

variable "address_name" {
  description = "Name for the global static IP address."
  type        = string
}

variable "url_map_name" {
  description = "Name for the URL map."
  type        = string
}

variable "path_matcher_name" {
  description = "Name for the path matcher."
  type        = string
}

variable "target_https_proxy_name" {
  description = "Name for the target HTTPS proxy."
  type        = string
}

variable "forwarding_rule_name" {
  description = "Name for the forwarding rule."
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
    route_rules = optional(list(object({
      priority = number
      paths    = list(string)
    })), [])
  }))
  default = {}
}

variable "default_custom_response_headers" {
  description = "A default list of custom response headers to apply to all backends."
  type        = list(string)
  default     = []
}
