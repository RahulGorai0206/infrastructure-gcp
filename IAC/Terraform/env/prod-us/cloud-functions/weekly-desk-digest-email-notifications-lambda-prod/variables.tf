variable "service_project_id" {
  description = "The Google Cloud project ID where the resources will be created."
  type        = string
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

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

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

variable "pubsub_config" {
  description = "The details of the Pub/Sub"
  type = map(object({
    topic_name          = string,
    topic_labels        = optional(map(string)),
    subscription_labels = optional(map(string)),
    pull_subscriptions = optional(list(object({
      name                         = string,
      ack_deadline_seconds         = optional(number),
      expiration_policy            = optional(string),
      dead_letter_topic            = optional(string),
      max_delivery_attempts        = optional(number),
      retain_acked_messages        = optional(bool),
      message_retention_duration   = optional(string),
      maximum_backoff              = optional(string),
      minimum_backoff              = optional(string),
      filter                       = optional(string),
      enable_message_ordering      = optional(bool),
      service_account              = optional(string),
      enable_exactly_once_delivery = optional(bool),
    })), [])
    push_subscriptions = optional(list(object({
      name                       = string,
      ack_deadline_seconds       = optional(number),
      push_endpoint              = optional(string),
      x-goog-version             = optional(string),
      oidc_service_account_email = optional(string),
      audience                   = optional(string),
      expiration_policy          = optional(string),
      dead_letter_topic          = optional(string),
      retain_acked_messages      = optional(bool),
      message_retention_duration = optional(string),
      max_delivery_attempts      = optional(number),
      maximum_backoff            = optional(string),
      minimum_backoff            = optional(string),
      filter                     = optional(string),
      enable_message_ordering    = optional(bool),
      no_wrapper                 = optional(bool),
      write_metadata             = optional(bool),
    })), [])
    cloud_storage_subscriptions = optional(list(object({
      name                       = string,
      bucket                     = string,
      filename_prefix            = optional(string),
      filename_suffix            = optional(string),
      filename_datetime_format   = optional(string),
      max_duration               = optional(string),
      max_bytes                  = optional(string),
      max_messages               = optional(string),
      output_format              = optional(string),
      write_metadata             = optional(bool),
      use_topic_schema           = optional(bool),
      ack_deadline_seconds       = optional(number),
      retain_acked_messages      = optional(bool),
      message_retention_duration = optional(string),
      enable_message_ordering    = optional(bool),
      expiration_policy          = optional(string),
      filter                     = optional(string),
      dead_letter_topic          = optional(string),
      max_delivery_attempts      = optional(number),
      maximum_backoff            = optional(string),
      minimum_backoff            = optional(string)
    })), [])
    schema = optional(object({
      name       = string
      type       = string
      definition = string
      encoding   = string
    }), null)
    topic_message_retention_duration = optional(string, null)
  }))
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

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
    container = optional(object({
      container_name       = string
      container_image      = string
      container_command    = optional(list(string))
      container_args       = optional(list(string))
      working_dir          = optional(string)
      depends_on_container = optional(list(string))
      ports = optional(list(object({
        name           = optional(string)
        container_port = number
      })), [])
      resources = optional(object({
        limits            = optional(map(string), {})
        cpu_idle          = optional(bool, true)
        startup_cpu_boost = optional(bool, true)
      }), {})
      startup_probe = optional(list(object({
        failure_threshold     = optional(number)
        initial_delay_seconds = optional(number)
        timeout_seconds       = optional(number)
        period_seconds        = optional(number)
        http_get = optional(list(object({
          path = string
          port = number
          http_headers = optional(list(object({
            name  = string
            value = string
          })), [])
        })), [])
        tcp_socket = optional(list(object({
          port = number
        })), [])
        grpc = optional(list(object({
          port    = number
          service = optional(string)
        })), [])
      })), [])
      liveness_probe = optional(list(object({
        failure_threshold     = optional(number)
        initial_delay_seconds = optional(number)
        timeout_seconds       = optional(number)
        period_seconds        = optional(number)
        http_get = optional(list(object({
          path = string
          port = number
          http_headers = optional(list(object({
            name  = string
            value = string
          })), [])
        })), [])
        tcp_socket = optional(list(object({
          port = number
        })), [])
        grpc = optional(list(object({
          port    = number
          service = optional(string)
        })), [])
      })), [])
      env_vars        = optional(map(string), {})
      env_secret_vars = optional(map(object({ secret = string, version = string })), {})
      volume_mounts = optional(list(object({
        name       = string
        mount_path = string
      })), [])
    }))
    volumes = optional(list(object({
      name = string
      secret = optional(object({
        secret = string
        items = optional(list(object({
          path    = string
          version = string
          mode    = optional(number)
        })), [])
      }))
      cloud_sql_instance = optional(object({
        instances = list(string)
      }))
      empty_dir = optional(object({
        medium     = optional(string)
        size_limit = optional(string)
      }))
      gcs = optional(object({
        bucket    = string
        read_only = optional(bool)
      }))
      nfs = optional(object({
        server    = string
        path      = string
        read_only = optional(bool)
      }))
    })), [])
    build_config = optional(object({
      source_location          = string
      function_target          = string
      image_uri                = optional(string)
      base_image               = optional(string) # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = optional(bool, true)
      environment_variables    = optional(map(string), {})
      service_account          = optional(string)
    }))
    service_annotations = optional(map(string), {})
    ingress             = optional(string)
    launch_stage        = optional(string)
    custom_audiences    = optional(list(string))
    binary_authorization = optional(list(object({
      breakglass_justification = optional(string)
      use_default              = optional(bool)
    })), [])
    service_scaling = optional(object({
      min_instance_count    = optional(number)
      max_instance_count    = optional(number)
      scaling_mode          = optional(string, "AUTOMATIC")
      manual_instance_count = optional(number)
    }))
    traffic = optional(list(object({
      percent  = number
      type     = optional(string)
      revision = optional(string)
      tag      = optional(string)
    })), [])
    members                   = optional(list(string), [])
    enable_prometheus_sidecar = optional(bool, false)
  }))
}

# ----------------------------------------------------
# EventArc ---
# ----------------------------------------------------

variable "eventarc_triggers" {
  description = "A list of Eventarc triggers. Supports simple triggers via 'event_filter_type' and complex triggers via 'matching_criteria'."
  type = list(object({
    name                    = string
    location                = string
    service_account_email   = string
    destination_run_service = string
    destination_run_region  = string
    labels                  = optional(map(string), {})
    destination_run_path    = optional(string, "/")
    event_filter_type       = optional(string)
    pubsub_topic_name       = optional(string)
    dynamic_dlq_topic_name  = optional(string) #This is defined for preserving dynamic code nature used in eventarc.tf to use in another resource block
    matching_criteria = optional(list(object({
      attribute = string
      value     = string
      operator  = optional(string)
    })), [])
  }))
  default = []
}

/****************************************/
# Secret Manager variables
/****************************************/

variable "secret_manager" {
  description = "The details of the Secret Manager."
  type = map(object({
    id     = string,
    labels = map(string)

  }))
  default = {
    secret_manager = {
      id     = ""
      labels = {}
    }
  }
}
