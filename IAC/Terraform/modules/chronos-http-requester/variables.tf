variable "project_id" {
  description = "The GCP project ID where resources will be deployed."
  type        = string
}

variable "region" {
  description = "The GCP region for resource deployment."
  type        = string
}

variable "configs" {
  description = "A list of objects, each defining a scheduled HTTP request."
  type = list(object({
    name            = string
    schedule        = string
    url             = string
    secret_name     = optional(string) # Optional: defaults to var.default_secret_name if not specified
    method          = optional(string, "GET")
    request_body    = optional(string) # The request body to send with the HTTP request
    time_zone       = optional(string, "UTC")
    max_retries     = optional(number, 3) # Number of retries for the Cloud Run job.
    paused          = optional(bool, false)
    shell_variables = optional(map(string)) # Optional: map of variable names to shell commands for dynamic substitution
  }))
}

variable "vpc_network_self_link" {
  description = "The self-link of the VPC network to connect the Cloud Run jobs to (e.g., 'projects/my-project/global/networks/my-vpc')."
  type        = string
}

variable "vpc_subnetwork_self_link" {
  description = "The self-link of the VPC subnetwork to connect the Cloud Run jobs to (e.g., 'projects/my-project/regions/us-central1/subnetworks/my-subnet')."
  type        = string
}

variable "deletion_protection" {
  description = "Whether to prevent the Cloud Run jobs from being accidentally destroyed. Should be set to false for test environments."
  type        = bool
  default     = true
}

variable "default_secret_name" {
  description = "Default secret name to use for all configs if secret_name is not specified in individual configs. This allows multiple jobs to share the same secret."
  type        = string
  default     = "chronos-http-request"
}
