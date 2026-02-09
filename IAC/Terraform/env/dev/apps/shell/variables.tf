variable "host_project_id" {
  description = "The ID of the host project where network resources are located."
  type        = string
}

variable "service_project_id" {
  description = "The ID of the service project where application resources are located."
  type        = string
}

variable "hostname_bucket_map" {
  description = "A map of hostnames to their corresponding GCS bucket configurations."
  type = map(object({
    gcs_bucket_name         = string
    backend_bucket_name     = optional(string, null)
    description             = optional(string, "Backend bucket for a static application")
    custom_response_headers = optional(list(string), null)
  }))
}

variable "domains" {
  description = "A list of all domain names that will be included in the SSL certificate."
  type        = list(string)
}

variable "address_name" {
  description = "The name for the global static IP address for the load balancer."
  type        = string
}

variable "certificate_name" {
  description = "The name for the SSL certificate."
  type        = string
}

variable "url_map_name" {
  description = "The name for the URL map used by the load balancer."
  type        = string
}

variable "target_https_proxy_name" {
  description = "The name for the target HTTPS proxy."
  type        = string
}

variable "forwarding_rule_name" {
  description = "The name for the forwarding rule."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "The ID of the Cloudflare zone."
  type        = string
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret in Secret Manager containing the Cloudflare API token."
  type        = string
}

variable "certificate_location" {
  description = "The location for the SSL certificate."
  type        = string
  default     = "global"
}

variable "enable_http_redirect" {
  description = "If true, an HTTP load balancer will be created to redirect HTTP traffic to HTTPS."
  type        = bool
  default     = true
}

variable "default_custom_response_headers" {
  description = "A list of default security headers to apply to backend buckets."
  type        = list(string)
  default = [
    "X-Frame-Options: DENY",
    "X-Content-Type-Options: nosniff",
    "X-XSS-Protection: 1; mode=block",
    "Referrer-Policy: strict-origin-when-cross-origin"
  ]
}
