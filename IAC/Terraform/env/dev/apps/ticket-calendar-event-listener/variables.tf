/******************************************
  Artifactory Repository Variables
 *****************************************/

variable "service_project_id" {
  type = string
}


variable "repo" {
  description = "The details of the Artifact Registries"
  type = map(object({
    repo_name   = string,
    region      = string,
    description = string,
    labels      = map(string)
  }))
}


### Pub/Sub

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

variable "cloud_run" {
  description = "The details of the Cloud Run"
  type = map(object({
    service_name                  = string,
    datadog_service_name          = optional(string),
    location                      = string,
    create_service_account        = bool,
    service_account               = string,
    cloud_run_deletion_protection = optional(bool),
    ingress                       = string,
    service_labels                = map(string),
    vpc_access = optional(object({
      connector = optional(string)
      egress    = optional(string)
      network_interfaces = optional(object({
        network    = optional(string)
        subnetwork = optional(string)
        tags       = optional(list(string))
      }))
    })),
    volumes = list(object({
      name = string
      secret = optional(object({
        secret       = string
        default_mode = optional(string)
        items = optional(object({
          path    = string
          version = optional(string)
          mode    = optional(string)
        }))
      }))
      cloud_sql_instance = optional(object({
        instances = optional(list(string))
      }))
      empty_dir = optional(object({
        medium     = optional(string)
        size_limit = optional(string)
      }))
      gcs = optional(object({
        bucket    = string
        read_only = optional(string)
      }))
      nfs = optional(object({
        server    = string
        path      = string
        read_only = optional(string)
      }))
    }))
    containers = list(object({
      container_name       = optional(string, null)
      container_image      = string
      working_dir          = optional(string, null)
      depends_on_container = optional(list(string), null)
      container_args       = optional(list(string), null)
      container_command    = optional(list(string), null)
      env_vars             = optional(map(string), {})
      env_secret_vars = optional(map(object({
        secret  = string
        version = string
      })), {})
      volume_mounts = optional(list(object({
        name       = string
        mount_path = string
      })), [])
      ports = optional(object({
        name           = optional(string)
        container_port = optional(number)
      }), {})
      resources = optional(object({
        limits = optional(object({
          cpu    = optional(string)
          memory = optional(string)
        }))
        cpu_idle          = optional(bool, true)
        startup_cpu_boost = optional(bool, false)
      }), {})
      startup_probe = optional(object({
        failure_threshold     = optional(number, null)
        initial_delay_seconds = optional(number, null)
        timeout_seconds       = optional(number, null)
        period_seconds        = optional(number, null)
        http_get = optional(object({
          path = optional(string)
          port = optional(string)
          http_headers = optional(list(object({
            name  = string
            value = string
          })), [])
        }), null)
        tcp_socket = optional(object({
          port = optional(number)
        }), null)
        grpc = optional(object({
          port    = optional(number)
          service = optional(string)
        }), null)
      }), null)
      liveness_probe = optional(object({
        failure_threshold     = optional(number, null)
        initial_delay_seconds = optional(number, null)
        timeout_seconds       = optional(number, null)
        period_seconds        = optional(number, null)
        http_get = optional(object({
          path = optional(string)
          port = optional(string)
          http_headers = optional(list(object({
            name  = string
            value = string
          })), null)
        }), null)
        tcp_socket = optional(object({
          port = optional(number)
        }), null)
        grpc = optional(object({
          port    = optional(number)
          service = optional(string)
        }), null)
      }), null)
    }))
    max_instance_request_concurrency = optional(string, "80"),
    template_annotations             = optional(map(string), null),
    scaling = object({
      min_instance_count = optional(number, 1)
      max_instance_count = optional(number, 5)
    })
  }))
}

variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
  }))
  default = {}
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

# # ### Serverless NEG config

# # variable "region" {
# #   description = "The GCP region where the Serverless NEGs will be created."
# #   type        = string
# # }

# # variable "neg-name" {
# #   description = "A base name to use as a prefix for all created Serverless NEGs."
# #   type        = string
# #   default     = "actions-service-neg"
# # }

# # variable "serverless_negs" {
# #   description = "A map of Serverless NEGs to create. Each key is a unique suffix for the NEG name, and the value contains a list of Cloud Run services to attach."
# #   type = map(object({
# #     cloud_run_services = list(string)
# #   }))
# #   default = {}
# # }

# # ### Google Managed certificate

# # variable "host_project_id" {
# #   type        = string
# #   description = "The Google Cloud project ID where the resources will be created."
# # }

# # variable "location" {
# #   type        = string
# #   description = "The location for the certificate resources. Must be 'global'."
# #   default     = "global"
# # }

# # variable "certificate_name" {
# #   type        = string
# #   description = "A unique name for the certificate resource (e.g., 'my-prod-cert')."
# # }

# # variable "certificate_description" {
# #   type        = string
# #   description = "An optional description for the certificate."
# #   default     = "Google Managed Certificate with DNS Authorization"
# # }

# # variable "domain_names" {
# #   type        = list(string)
# #   description = "A list of domain names to secure with the certificate (e.g., [\"www.example.com\", \"api.example.com\"])."
# # }

# # ### Variables for load balancers ###

# # variable "service_project_id" {
# #   type        = string
# #   description = "The project ID of the service project where the NEG resides."
# # }

# # variable "prefix" {
# #   type        = string
# #   description = "A prefix used for naming resources (e.g., 'dev', 'prod')."
# # }

# # variable "name" {
# #   type        = string
# #   description = "A unique name for the load balancer instance (e.g., 'api')."
# # }

# # variable "domain" {
# #   type        = string
# #   description = "The domain name for the Google-managed SSL certificate (e.g., 'rahuldev.co')."
# # }

# # variable "certificate_map_name" {
# #   description = "The name for the Certificate Map."
# #   type        = string
# # }

# # variable "certificate_map_description" {
# #   description = "A description for the Certificate Map."
# #   type        = string
# #   default     = "Certificate map for the load balancer"
# # }

# # variable "backend_config" {
# #   type = object({
# #     neg_name = string
# #     region   = string
# #   })
# #   description = "Configuration for the Serverless NEG backend in the Service Project."
# # }

# # variable "routing_rules" {
# #   description = "A list of routing rules for host and path-based redirects."
# #   type = list(object({
# #     hostnames = list(string)
# #     path_redirects = list(object({
# #       source_paths  = list(string)
# #       redirect_path = string
# #     }))
# #   }))
# #   default = []
# # }

# ### Pub/Sub

# variable "pubsub_config" {
#   description = "The details of the Pub/Sub"
#   type = map(object({
#     topic_name          = string,
#     topic_labels        = optional(map(string)),
#     subscription_labels = optional(map(string)),
#     pull_subscriptions = optional(list(object({
#       name                         = string,
#       ack_deadline_seconds         = optional(number),
#       expiration_policy            = optional(string),
#       dead_letter_topic            = optional(string),
#       max_delivery_attempts        = optional(number),
#       retain_acked_messages        = optional(bool),
#       message_retention_duration   = optional(string),
#       maximum_backoff              = optional(string),
#       minimum_backoff              = optional(string),
#       filter                       = optional(string),
#       enable_message_ordering      = optional(bool),
#       service_account              = optional(string),
#       enable_exactly_once_delivery = optional(bool),
#     })), [])
#     push_subscriptions = optional(list(object({
#       name                       = string,
#       ack_deadline_seconds       = optional(number),
#       push_endpoint              = optional(string),
#       x-goog-version             = optional(string),
#       oidc_service_account_email = optional(string),
#       audience                   = optional(string),
#       expiration_policy          = optional(string),
#       dead_letter_topic          = optional(string),
#       retain_acked_messages      = optional(bool),
#       message_retention_duration = optional(string),
#       max_delivery_attempts      = optional(number),
#       maximum_backoff            = optional(string),
#       minimum_backoff            = optional(string),
#       filter                     = optional(string),
#       enable_message_ordering    = optional(bool),
#       no_wrapper                 = optional(bool),
#       write_metadata             = optional(bool),
#     })), [])
#     cloud_storage_subscriptions = optional(list(object({
#       name                       = string,
#       bucket                     = string,
#       filename_prefix            = optional(string),
#       filename_suffix            = optional(string),
#       filename_datetime_format   = optional(string),
#       max_duration               = optional(string),
#       max_bytes                  = optional(string),
#       max_messages               = optional(string),
#       output_format              = optional(string),
#       write_metadata             = optional(bool),
#       use_topic_schema           = optional(bool),
#       ack_deadline_seconds       = optional(number),
#       retain_acked_messages      = optional(bool),
#       message_retention_duration = optional(string),
#       enable_message_ordering    = optional(bool),
#       expiration_policy          = optional(string),
#       filter                     = optional(string),
#       dead_letter_topic          = optional(string),
#       max_delivery_attempts      = optional(number),
#       maximum_backoff            = optional(string),
#       minimum_backoff            = optional(string)
#     })), [])
#     schema = optional(object({
#       name       = string
#       type       = string
#       definition = string
#       encoding   = string
#     }), null)
#     topic_message_retention_duration = optional(string, null)
#   }))
# }



# /******************************************
#    Variables for GCS Bucket
#   *****************************************/


# variable "gcs_bucket" {
#   description = "The details of the Cloud Storage Buckets."
#   type = map(object({
#     app_name           = string,
#     location           = string,
#     versioning         = bool,
#     storage_class      = string,
#     bucket_policy_only = bool,
#     force_destroy      = bool,
#     enable_neg         = bool,
#     neg_default_port   = optional(string),
#     port               = optional(string),
#     labels             = map(string),
#     data_locations     = list(string),
#     retention_policy = object({
#       is_locked        = bool
#       retention_period = number
#     })
#     iam_members = optional(list(object({
#       role   = string
#       member = string
#     })), [])
#   }))
# }
