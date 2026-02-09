# ---------------------------------
# ---  Project & Naming Config  ---
# ---------------------------------

variable "name" {
  description = "A friendly name for the load balancer and its components."
  type        = string
}

variable "prefix" {
  description = "A prefix used for all resource names to ensure uniqueness."
  type        = string
  default     = "tf"
}

variable "host_project_id" {
  description = "The project ID of the host project where the load balancer frontend will be created."
  type        = string
}

variable "service_project_id" {
  description = "The project ID of the service project where the backend services/buckets will be created."
  type        = string
}

# ------------------------------------
# ---  Frontend (IP & Proxy) Config  ---
# ------------------------------------

variable "create_static_ip" {
  description = "If true, create a new static IP address for the load balancer."
  type        = bool
  default     = true
}

variable "existing_static_ip_address" {
  description = "The self-link of an existing static IP address to use. Used if create_static_ip is false."
  type        = string
  default     = ""
}

variable "enable_http_to_https_redirect" {
  description = "If true, create forwarding rules and proxies to redirect HTTP traffic to HTTPS."
  type        = bool
  default     = true
}

variable "certificate_map_name" {
  description = "The name of the Certificate Manager map in the host project."
  type        = string
}

variable "ssl_policy" {
  description = "Optional self-link of an SSL policy to attach to the HTTPS proxy."
  type        = string
  default     = null
}

# ---------------------------------
# ---  Backend & Routing Config  ---
# ---------------------------------

variable "backend_services" {
  description = "A map of backend service configurations, keyed by a logical name (e.g., 'api', 'webapp'). These are typically for Serverless NEGs."
  type = map(object({
    protocol   = string
    enable_cdn = bool
    iap = optional(object({
      enabled              = optional(bool, false)
      oauth2_client_id     = optional(string, null)
      oauth2_client_secret = optional(string, null)
    }), null)
    region   = string
    neg_name = string
  }))
  default = {}
}

variable "backend_buckets" {
  description = "A map of backend bucket configurations, keyed by a logical name (e.g., 'assets', 'static-site')."
  type = map(object({
    description      = string
    bucket_name      = string
    enable_cdn       = bool
    compression_mode = optional(string, null)
  }))
  default = {}
}

variable "default_backend_key" {
  description = "The key from the 'backend_services' map that should be used as the global default service for requests that do not match any host rule."
  type        = string
}

variable "routing_rules" {
  description = "A list of rules to configure the URL map's host and path matching."
  type = list(object({
    hostnames           = list(string)
    default_backend_key = string

    # --- MODIFIED: All rule blocks are now optional ---

    # (Optional) Simple path-based routing.
    path_rules = optional(list(object({
      paths       = list(string)
      backend_key = string
    })), [])

    # (Optional) Simple path-based redirects.
    path_redirects = optional(list(object({
      source_paths  = list(string)
      redirect_path = string
    })), [])

    # (Optional) Simple path-based routing to backend buckets.
    backend_bucket_paths = optional(list(object({
      paths      = list(string)
      bucket_key = string
    })), [])

    # (Optional) Advanced, priority-based routing rules.
    route_rules = optional(list(object({
      priority    = number
      description = optional(string)
      backend_key = string
      match_rules = list(object({
        full_path_match     = optional(string)
        prefix_match        = optional(string)
        path_template_match = optional(string)
      }))
    })), [])

  }))
  default = []
}