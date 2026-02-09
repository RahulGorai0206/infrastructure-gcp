# Copyright 2025 Rahul Powered
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

variable "project_id" {
  description = "The ID of the project in which the resource belongs."
  type        = string
}

variable "name" {
  description = "Name of the Cloud Run service."
  type        = string
}

variable "location" {
  description = "The location of the cloud run service"
  type        = string
}

variable "description" {
  description = "User-provided description of the service."
  type        = string
  default     = null
}

variable "service_labels" {
  description = "A set of key/value label pairs to assign to the service."
  type        = map(string)
  default     = {}
}

variable "service_annotations" {
  description = "A set of key/value annotation pairs to assign to the service."
  type        = map(string)
  default     = {}
}

variable "ingress" {
  description = "Ingress settings for the service. Can be ALL, INTERNAL_ONLY, or INTERNAL_AND_CLOUD_LOAD_BALANCING."
  type        = string
  default     = "INGRESS_TRAFFIC_ALL"
}

variable "invoker_iam_disabled" {
  description = "Whether to disable IAM policy for the service."
  type        = bool
  default     = null
}

variable "launch_stage" {
  description = "The launch stage of the service."
  type        = string
  default     = null
}

variable "custom_audiences" {
  description = "A list of custom audiences for the service."
  type        = list(string)
  default     = []
}

variable "deletion_protection" {
  description = "Whether to enable deletion protection for the service."
  type        = bool
  default     = false
}

variable "revision" {
  description = "The revision name for the template."
  type        = string
  default     = null
}

variable "template_labels" {
  description = "A set of key/value label pairs to assign to the template."
  type        = map(string)
  default     = {}
}

variable "template_annotations" {
  description = "A set of key/value annotation pairs to assign to the template."
  type        = map(string)
  default     = {}
}

variable "timeout" {
  description = "Timeout for requests to the service."
  type        = string
  default     = "300s"
}

variable "create_service_account" {
  description = "Whether to create a new service account for the service."
  type        = bool
  default     = false
}

variable "service_account" {
  description = "The email address of the service account to be used by the service. If not provided, the default compute service account is used."
  type        = string
  default     = null
}

variable "service_account_project_roles" {
  description = "A list of IAM roles to assign to the service account."
  type        = list(string)
  default     = []
}

variable "execution_environment" {
  description = "The execution environment for the service. Can be EXECUTION_ENVIRONMENT_GEN1 or EXECUTION_ENVIRONMENT_GEN2."
  type        = string
  default     = "EXECUTION_ENVIRONMENT_GEN2"
}

variable "encryption_key" {
  description = "The CMEK key to use for encryption."
  type        = string
  default     = null
}

variable "max_instance_request_concurrency" {
  description = "The maximum number of concurrent requests that can be handled by a single instance."
  type        = number
  default     = null
}

variable "session_affinity" {
  description = "Whether to enable session affinity for the service."
  type        = bool
  default     = false
}

variable "template_scaling" {
  description = "Scaling configuration for the service."
  type = object({
    min_instance_count = number
    max_instance_count = number
  })
  default = null
}

variable "service_scaling" {
  description = "Scaling configuration for the service."
  type = object({
    min_instance_count    = number
    max_instance_count    = number
    scaling_mode          = string
    manual_instance_count = number
  })
  default = {
    manual_instance_count = 0
    min_instance_count    = 0
    scaling_mode          = "AUTOMATIC"
    max_instance_count    = null
  }
}

variable "build_config" {
  description = "Build configuration for the service."
  type = object({
    source_location          = string
    function_target          = string
    image_uri                = optional(string)
    base_image               = optional(string) # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
    enable_automatic_updates = optional(bool, true)
    environment_variables    = optional(map(string), {})
    service_account          = optional(string)
  })
  default = null
}

variable "vpc_access" {
  description = "VPC access configuration for the service."
  type = object({
    connector = string
    egress    = string
    network_interfaces = list(object({
      network    = string
      subnetwork = string
      tags       = list(string)
    }))
  })
  default = null
}

variable "container" {
  description = "Container configuration for the service."
  type = object({
    name           = optional(string)
    image          = string
    base_image_uri = optional(string)
    command        = optional(list(string))
    args           = optional(list(string))
    working_dir    = optional(string)
    ports = optional(list(object({
      name           = string
      container_port = number
    })), [])
    resources = optional(object({
      limits            = map(string)
      cpu_idle          = bool
      startup_cpu_boost = bool
      }), {
      limits = {
        "cpu"    = "1000m"
        "memory" = "512Mi"
      }
      cpu_idle          = true
      startup_cpu_boost = false
    })
    startup_probe = optional(object({
      failure_threshold     = number
      initial_delay_seconds = number
      timeout_seconds       = number
      period_seconds        = number
      http_get = optional(object({
        path = string
        port = number
        http_headers = optional(list(object({
          name  = string
          value = string
        })), [])
      }))
      tcp_socket = optional(object({
        port = number
      }))
    }))
    liveness_probe = optional(object({
      failure_threshold     = number
      initial_delay_seconds = number
      timeout_seconds       = number
      period_seconds        = number
      http_get = optional(object({
        path = string
        port = number
      }))
      tcp_socket = optional(object({
        port = number
      }))
    }))
    env_vars = optional(map(string), {})
    env_secret_vars = optional(map(object({
      secret  = string
      version = string
    })), {})
    volume_mounts = optional(list(object({
      name       = string
      mount_path = string
    })), [])
  })
}
