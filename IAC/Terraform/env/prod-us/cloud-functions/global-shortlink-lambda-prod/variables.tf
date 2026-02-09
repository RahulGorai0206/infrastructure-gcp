variable "service_project_id" {
  description = "The ID of the GCP project where the Cloud Run services will be created."
  type        = string
}


variable "binding_sa_key" {
  description = "The sa key for the binding which holds the cloud service name."
  type        = string
}


variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
  }))
  default = {}
}

variable "bucket_iam_bindings" {
  description = "A map where the key is a unique identifier (e.g., bucket name) and the value is an object defining the bucket and the role for IAM binding."
  type = map(object({
    bucket = string
    role   = string
  }))
}

variable "secret_iam_bindings" {
  description = "A map of IAM member bindings for the secrets."
  type = map(object({
    secret_name = string
    role        = string
  }))
  default = {}
}

variable "cloud_run_services" {
  description = "A list of Cloud Run service configurations."
  type = list(object({
    service_name                     = string
    location                         = string
    node_version                     = string
    description                      = optional(string)
    service_labels                   = optional(map(string), {})
    invoker_iam_disabled             = optional(bool, false)
    deletion_protection              = optional(bool, false)
    revision                         = optional(string)
    template_labels                  = optional(map(string), {})
    template_annotations             = optional(map(string), {})
    timeout                          = optional(string)
    service_account                  = optional(string)
    create_service_account           = optional(bool, false)
    service_account_project_roles    = optional(list(string), [])
    ingress                          = optional(string)
    execution_environment            = optional(string)
    encryption_key                   = optional(string)
    max_instance_request_concurrency = optional(number)
    session_affinity                 = optional(bool, false)
    template_scaling = optional(object({
      min_instance_count = optional(number)
      max_instance_count = optional(number)
    }))
    service_scaling = optional(object({
      min_instance_count    = optional(number)
      max_instance_count    = optional(number)
      scaling_mode          = optional(string)
      manual_instance_count = optional(number)
    }))
    vpc_access = optional(object({
      connector = optional(string)
      egress    = string
      network_interfaces = optional(list(object({
        network    = string
        subnetwork = string
        tags       = optional(list(string))
      })), [])
    }))
    container = object({
      name        = optional(string)
      image       = string
      command     = optional(list(string))
      args        = optional(list(string))
      working_dir = optional(string)
      ports = optional(list(object({
        name           = optional(string)
        container_port = number
      })), [])
      resources = optional(object({
        limits            = optional(map(string), {})
        cpu_idle          = optional(bool, true)
        startup_cpu_boost = optional(bool, false)
      }), {})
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
      env_vars        = optional(map(string), {})
      env_secret_vars = optional(map(object({ secret = string, version = string })), {})
      volume_mounts = optional(list(object({
        name       = string
        mount_path = string
      })), [])
    })
    build_config = object({
      source_location          = string
      function_target          = string
      base_image               = optional(string)
      enable_automatic_updates = optional(bool, true)
    })
  }))
}
