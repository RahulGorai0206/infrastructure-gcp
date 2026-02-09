variable "service_project_id" {
  type = string
}

variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
  }))
  default = {}
}

variable "bucket_iam_binding" {
  description = "A map where the key is a unique identifier (e.g., bucket name) and the value is an object defining the bucket and the role for IAM binding."
  type = map(object({
    bucket = string
    role   = string
  }))
}

variable "pubsub_iam_bindings" {
  description = "A configuration for Pub/Sub IAM bindings, containing separate maps for topic and subscription bindings."
  type = object({
    topic_bindings = optional(map(object({
      topic_name = string
      role       = string
    })), {})
    subscription_bindings = optional(map(object({
      subscription_name = string
      role              = string
    })), {})
  })

  default = {
    topic_bindings        = {}
    subscription_bindings = {}
  }
}

variable "secret_iam_bindings" {
  description = "A map of IAM member bindings for the secrets."
  type = map(object({
    secret_name = string
    role        = string
  }))
  default = {}
}

variable "pubsub_config" {
  description = "The details of the Pub/Sub"
  type = map(object({
    topic_name   = string,
    topic_labels = optional(map(string))
  }))
}

variable "cloud_run_services" {
  description = "A list of Cloud Run service configurations."
  type = list(object({
    service_name                     = string
    location                         = string
    node_version                     = string
    description                      = optional(string)
    service_labels                   = optional(map(string), {})
    service_annotations              = optional(map(string), {})
    ingress                          = optional(string)
    launch_stage                     = optional(string)
    custom_audiences                 = optional(list(string))
    deletion_protection              = optional(bool, false)
    revision                         = optional(string)
    template_labels                  = optional(map(string), {})
    template_annotations             = optional(map(string), {})
    timeout                          = optional(string)
    service_account                  = optional(string)
    create_service_account           = optional(bool, false)
    service_account_project_roles    = optional(list(string), [])
    execution_environment            = optional(string)
    encryption_key                   = optional(string)
    max_instance_request_concurrency = optional(number)
    session_affinity                 = optional(bool, false)
    template_scaling = optional(object({
      min_instance_count = optional(number)
      max_instance_count = optional(number)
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
        failure_threshold     = optional(number)
        initial_delay_seconds = optional(number)
        timeout_seconds       = optional(number)
        period_seconds        = optional(number)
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
      }), null)
      liveness_probe = optional(object({
        failure_threshold     = optional(number)
        initial_delay_seconds = optional(number)
        timeout_seconds       = optional(number)
        period_seconds        = optional(number)
        http_get = optional(object({
          path = string
          port = number
        }))
      }), null)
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

variable "eventarc_triggers" {
  description = "A list of Eventarc triggers with all configurations."
  type = list(object({
    location                = string
    name                    = string
    labels                  = map(string)
    service_account_email   = string
    destination_run_service = string
    destination_run_region  = string
    destination_run_path    = string
    pubsub_topic_name       = string
    event_filter_type       = string
  }))
}