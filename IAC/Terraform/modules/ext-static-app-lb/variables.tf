variable "host_project_id" {
  description = "The project ID of the host project in a Shared VPC setup."
  type        = string
}

variable "service_project_id" {
  description = "The project ID of the service project where backends reside."
  type        = string
}

variable "domains" {
  description = "A list of domain names for the load balancer's certificate and host rules."
  type        = list(string)
}

variable "address_name" {
  description = "Name for the google_compute_global_address resource."
  type        = string
}
variable "certificate_name" {
  description = "Name for the google_certificate_manager_certificate resource."
  type        = string
}
variable "url_map_name" {
  description = "Name for the google_compute_url_map resource."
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

variable "hostname_bucket_map" {
  description = <<-EOT
    Map of hostnames to their GCS bucket configurations for static app hosting.
    Each hostname will route all paths (/**) to its configured GCS bucket.

    Example:
    {
      "app1.example.com" = {
        gcs_bucket_name = "my-app1-bucket"
        description     = "App 1 static assets"
      }
      "app2.example.com" = {
        gcs_bucket_name = "my-app2-bucket"
      }
    }
  EOT
  type = map(object({
    gcs_bucket_name         = string
    backend_bucket_name     = optional(string, null)
    description             = optional(string, "Backend bucket for static app")
    custom_response_headers = optional(list(string), null)
  }))
}

variable "default_custom_response_headers" {
  description = "Default security headers to add to all backend buckets if not overridden."
  type        = list(string)
  default = [
    "X-Frame-Options: DENY",
    "X-Content-Type-Options: nosniff",
    "X-XSS-Protection: 1; mode=block",
    "Referrer-Policy: strict-origin-when-cross-origin"
  ]
}

variable "enable_http_redirect" {
  description = "Enable HTTP to HTTPS redirect on port 80."
  type        = bool
  default     = true
}

variable "cloudflare_zone_id" {
  description = "The Zone ID of the domain in Cloudflare."
  type        = string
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

variable "enable_public_access" {
  description = "Enable public read access (allUsers:objectViewer) for all buckets managed by this load balancer. Note: Organization policies may prevent public access."
  type        = bool
  default     = false
}
