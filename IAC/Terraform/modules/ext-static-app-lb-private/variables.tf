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
    Map of hostnames to their GCS bucket configurations for static app hosting with private bucket access.
    Each hostname will route all paths (/**) to its configured GCS bucket via backend service with HMAC authentication.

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
    backend_service_name    = optional(string, null)
    neg_name                = optional(string, null)
    service_account_id      = optional(string, null)
    description             = optional(string, "Backend service for static app with private bucket access")
    compression_mode        = optional(string, "AUTOMATIC")
    custom_request_headers  = optional(list(string), null)
    custom_response_headers = optional(list(string), null)
    # Paths that should be served directly from GCS (not rewritten to index.html)
    # Default covers common static asset patterns for SPAs
    static_asset_paths = optional(list(string), [
      "/static/**",       # Common for React/Next.js (includes nested)
      "/assets/**",       # General assets directory (includes nested)
      "/js/**",           # JavaScript directory (nested)
      "/css/**",          # CSS directory (nested)
      "/images/**",       # Images directory (nested)
      "/img/**",          # Alternative images directory (nested)
      "/fonts/**",        # Fonts directory (nested)
      "/media/**",        # Media directory (nested)
      "/*.js",            # Root level JS files
      "/*.css",           # Root level CSS files
      "/*.map",           # Source map files at root
      "/static/**/*.map", # Nested source maps
      "/js/**/*.map",     # JS source maps
      "/*.xml",           # XML files (sitemap, etc)
      "/*.svg",           # SVG files at root
      "/favicon.ico",     # Favicon
      "/robots.txt",      # Robots file
      "/manifest.json",   # PWA manifest
      "/*.png",           # Root level images
      "/*.jpg",
      "/*.jpeg",
      "/*.gif",
      "/*.webp",
      "/*.ico",
      "/*.woff", # Root level fonts
      "/*.woff2",
      "/*.ttf",
      "/*.eot",
      "/*.otf"
    ])
    cdn_policy = optional(object({
      cache_mode                   = optional(string, "FORCE_CACHE_ALL")
      client_ttl                   = optional(number, null) # Only used with CACHE_ALL_STATIC
      default_ttl                  = optional(number, null) # Only used with CACHE_ALL_STATIC
      max_ttl                      = optional(number, null) # Only used with CACHE_ALL_STATIC
      negative_caching             = optional(bool, true)
      serve_while_stale            = optional(number, 86400)
      signed_url_cache_max_age_sec = optional(number, 0)
    }), {})
  }))
}

variable "default_custom_response_headers" {
  description = "Default security headers to add to all backend services if not overridden."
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

variable "dummy_aws_region" {
  description = "Dummy AWS region required for HMAC authentication configuration (not actually used for routing)."
  type        = string
  default     = "us-central1"
}

