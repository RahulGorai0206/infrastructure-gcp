# Core configuration
variable "project_id" {
  description = "The project ID to deploy to"
  type        = string
}

variable "location" {
  description = "Cloud Run job deployment location"
  type        = string
}

variable "service_name" {
  description = "The name of the service this migration job belongs to"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod-us, prod-eu)"
  type        = string
}

variable "image" {
  description = "GCR hosted image URL to deploy for migration"
  type        = string
}

# Container configuration
variable "container_command" {
  type        = list(string)
  description = "Leave blank to use the ENTRYPOINT command defined in the container image, include these only if image entrypoint should be overwritten"
  default     = []
}

variable "argument" {
  type        = list(string)
  description = "Arguments passed to the ENTRYPOINT command, include these only if image entrypoint needs arguments"
  default     = []
}

variable "env_vars" {
  type = list(object({
    value = string
    name  = string
  }))
  description = "Environment variables"
  default     = []
}

variable "env_secret_vars" {
  type = list(object({
    name = string
    value_source = set(object({
      secret_key_ref = object({
        secret  = string
        version = optional(string, "latest")
      })
    }))
  }))
  description = "Environment variables (Secret Manager)"
  default     = []
}

# Volume configuration
variable "volumes" {
  type = list(object({
    name = string
    cloud_sql_instance = optional(object({
      instances = set(string)
    }))
    gcs = optional(object({
      bucket        = string
      read_only     = optional(bool)
      mount_options = optional(list(string))
    }))
    secret = optional(object({
      secret_name = string
      items = list(object({
        path    = string
        version = string
      }))
    }))
  }))
  description = "A list of Volumes to make available to containers."
  default     = []
}

variable "volume_mounts" {
  type = list(object({
    name       = string
    mount_path = string
  }))
  description = "Volume to mount into the container's filesystem."
  default     = []
}

# Job execution configuration
variable "parallelism" {
  type        = number
  default     = 1
  description = "Specifies the maximum desired number of tasks the execution should run at given time. Set to 1 to prevent concurrent migrations."
}

variable "task_count" {
  type        = number
  default     = 1
  description = "Specifies the desired number of tasks the execution should run. Set to 1 for migrations."
}

variable "max_retries" {
  type        = number
  default     = 0
  description = "Number of retries allowed per Task, before marking this Task failed. Set to 0 for migrations to fail fast."
}

variable "timeout" {
  type        = string
  description = "Max allowed time duration the Task may be active before the system will actively try to mark it failed and kill associated containers."
  default     = "1800s" # 30 minutes for migrations
  validation {
    condition     = can(regex("^[0-9]+(\\.[0-9]{1,9})?s$", var.timeout))
    error_message = "The value must be a duration in seconds with up to nine fractional digits, ending with 's'. Example: \"3.5s\"."
  }
}

# Resource configuration
variable "limits" {
  type = object({
    cpu    = optional(string)
    memory = optional(string)
  })
  description = "Resource limits to the container"
  default = {
    cpu    = "1000m"
    memory = "512Mi"
  }
}

# Service account configuration
variable "service_account_email" {
  type        = string
  description = "Service Account email needed for the job"
  default     = ""
}

# VPC configuration
variable "vpc_access" {
  type = object({
    connector = optional(string)
    egress    = optional(string)
    network_interfaces = optional(object({
      network    = optional(string)
      subnetwork = optional(string)
      tags       = optional(list(string))
    }))
  })
  description = "Configure this to enable your service to send traffic to a VPC. Set egress to PRIVATE_RANGES_ONLY or ALL_TRAFFIC. Choose a connector or network_interfaces (for direct VPC egress). For details: https://cloud.google.com/run/docs/configuring/connecting-vpc"
  default     = null
}

# Access control
variable "invoker_members" {
  description = "List of members who can invoke the job. Ex: ['user:alice@example.com', 'group:devops@example.com']"
  type        = list(string)
  default     = []
}

# Labels and metadata
variable "labels" {
  type        = map(string)
  default     = {}
  description = "A set of key/value label pairs to assign to the Cloud Run job."
}

variable "launch_stage" {
  type        = string
  description = "The launch stage. (see https://cloud.google.com/products#product-launch-stages). Defaults to GA."
  default     = ""
}

# Deletion protection
variable "cloud_run_deletion_protection" {
  type        = bool
  description = "This field prevents Terraform from destroying or recreating the Cloud Run v2 Jobs and Services"
  default     = true
}
