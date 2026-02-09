variable "host_project_id" {
  description = "The GCP project ID where the load balancer frontend is created."
  type        = string
}

variable "service_project_id" {
  description = "The GCP project ID where backends and secrets reside."
  type        = string
}

variable "name" {
  description = "The base name for the internal load balancer and its components."
  type        = string
}

variable "region" {
  description = "The GCP region for the internal load balancer."
  type        = string
}

variable "network_self_link" {
  description = "The self-link of the VPC network."
  type        = string
}

variable "subnet_self_link" {
  description = "The self-link of the subnet for the forwarding rule."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "The default Cloudflare Zone ID to use if a per-certificate zone_id is not specified."
  type        = string
  default     = null
}

variable "cloudflare_api_token_secret_name" {
  description = "The name of the secret containing the Cloudflare API token."
  type        = string
}

variable "cloudflare_api_token_secret_version" {
  description = "The version of the Cloudflare API token secret. Defaults to 'latest'."
  type        = string
  default     = "latest"
}

variable "managed_certificates" {
  description = "A map of certificate configurations. The key is the logical name for the certificate."
  type = map(object({
    domain_name              = string
    description              = optional(string, "Managed certificate")
    create_dns_record        = bool
    create_validation_record = bool
    zone_id                  = optional(string)
  }))
  default = {}
}

variable "backends" {
  description = "A map of backend services for the load balancer."
  type = map(object({
    service_project_id  = optional(string)
    serverless_neg_name = string
    log_config = optional(object({
      enable      = optional(bool, false)
      sample_rate = optional(number, 1.0)
    }))
    route_rules = optional(list(object({
      priority   = number
      match_mode = optional(string)
      paths      = list(string)
    })), [])
  }))

  validation {
    condition = alltrue([
      for backend in values(var.backends) : alltrue([
        for rule in backend.route_rules : contains(["PREFIX_MATCH", "PATH_TEMPLATE_MATCH", "FULL_PATH_MATCH", "REGEX_MATCH"], rule.match_mode)
        if rule.match_mode != null
      ])
    ])
    error_message = "match_mode must be one of: PREFIX_MATCH, PATH_TEMPLATE_MATCH, FULL_PATH_MATCH, REGEX_MATCH."
  }
}

variable "default_service_key" {
  description = "The key from the `backends` map to use as the default service."
  type        = string
}

variable "labels" {
  description = "A map of labels to apply to the forwarding rule."
  type        = map(string)
  default     = {}
}

variable "int_create_address" {
  description = "If true, creates a new internal IP address for the LB."
  type        = bool
  default     = true
}

variable "int_address_name" {
  description = "The name of an existing internal IP address to look up."
  type        = string
  default     = null
}

variable "address" {
  description = "A specific IP address to assign to the forwarding rule."
  type        = string
  default     = null
}

variable "enable_advanced_routing" {
  description = "If true, uses advanced routing features (route_rules) instead of simple path matchers."
  type        = bool
  default     = false
}