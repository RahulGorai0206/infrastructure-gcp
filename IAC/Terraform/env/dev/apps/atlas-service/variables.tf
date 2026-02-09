variable "host_project_id" {
  type = string
}
variable "service_project_id" {
  type = string
}

/******************************************
  Details of Artifact Repository
 *****************************************/

variable "repo" {
  description = "The details of the Artifact Registries"
  type = map(object({
    repo_name   = string,
    region      = string,
    description = string,
    labels      = map(string)
  }))
}


variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
    project_level_roles  = optional(list(string), [])
  }))
  default = {}
}

variable "secret_iam_bindings" {
  description = "A map of IAM member bindings for the secrets."
  type = map(object({
    secret_name = string
    role        = string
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

variable "bucket_iam_binding" {
  description = "A map where the key is a unique identifier (e.g., bucket name) and the value is an object defining the bucket and the role for IAM binding."
  type = map(object({
    bucket = string
    role   = string
  }))
}

/******************************************
  Details of Cloud Run
 *****************************************/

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

/******************************************
  Details Pub-Sub configurations
 *****************************************/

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

/******************************************
  Google Managed certificate Variables
*****************************************/

variable "location" {
  type        = string
  description = "The location for the certificate resources. Must be 'global'."
  default     = "global"
}

variable "certificate_name" {
  type        = string
  description = "A unique name for the certificate resource (e.g., 'my-prod-cert')."
}

# variable "int_certificate_name" {
#   type        = string
#   description = "A unique name for the certificate resource (e.g., 'my-prod-cert')."
# }

variable "int_certificates" {
  description = "A map of certificate configurations, where the key is the desired certificate name and the value contains the domain and description."
  type = map(object({
    domain_name = string
    description = optional(string, "Managed by Terraform")
  }))
  default = {}
}


variable "certificate_description" {
  type        = string
  description = "An optional description for the certificate."
  default     = "Google Managed Certificate with DNS Authorization"
}

variable "domain_names" {
  type        = list(string)
  description = "A list of domain names to secure with the certificate."
}

# variable "int_domain_names" {
#   type        = list(string)
#   description = "The domain name for the Google-managed SSL certificate (e.g., 'rahuldev.co')."
# }


/******************************************
  Details of Load Balancer configurations
 *****************************************/

variable "certificate_map_description" {
  description = "A description for the Certificate Map."
  type        = string
  default     = "Certificate map for the load balancer"
}

variable "name" {
  description = "A friendly name for the load balancer and its components."
  type        = string
}

variable "prefix" {
  description = "A prefix used for all resource names to ensure uniqueness."
  type        = string
  default     = "tf"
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

variable "backend_services" {
  description = "A map of backend service configurations, keyed by a logical name (e.g., 'api', 'webapp'). These are typically for Serverless NEGs."
  type = map(object({
    protocol   = string
    enable_cdn = bool
    region     = string
    neg_name   = string
  }))
  default = {}
}

variable "backend_buckets" {
  description = "A map of backend bucket configurations, keyed by a logical name (e.g., 'assets', 'static-site')."
  type = map(object({
    description = string
    bucket_name = string
    enable_cdn  = bool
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

    # --- Keep your existing rules, but make them optional for flexibility ---
    path_rules = optional(list(object({
      paths       = list(string)
      backend_key = string
    })), [])

    path_redirects = optional(list(object({
      source_paths  = list(string)
      redirect_path = string
    })), [])

    backend_bucket_paths = optional(list(object({
      paths      = list(string)
      bucket_key = string
    })), [])

    # --- ADD THIS NEW BLOCK ---
    # This teaches Terraform about the advanced route_rules structure.
    route_rules = optional(list(object({
      priority    = number
      backend_key = string
      match_rules = list(object({
        full_path_match     = optional(string)
        prefix_match        = optional(string)
        path_template_match = optional(string)
      }))
    })), [])
    # --- END OF ADDITION ---

  }))
  default = []
}


/******************************************
  Internal LB config Variables
*****************************************/

variable "int_lb_name" {
  description = "The base name for the internal load balancer and its components."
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

variable "int_managed_certificates" {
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
  type        = any
}

variable "int_default_service_key" {
  description = "The key from the `backends` map to use as the default service."
  type        = string
}

variable "labels" {
  description = "A map of labels to apply to the forwarding rule."
  type        = map(string)
  default     = {}
}

/******************************************
 Details of Serverless Neg configurations
*****************************************/

variable "region" {
  description = "The GCP region where the Serverless NEGs will be created."
  type        = string
}

variable "neg-name" {
  description = "A base name to use as a prefix for all created Serverless NEGs."
  type        = string
  default     = ""
}

variable "serverless_negs" {
  description = "A map of Serverless NEGs to create. Each key is a unique suffix for the NEG name, and the value contains a list of Cloud Run services to attach."
  type = map(object({
    cloud_run_services = list(string)
  }))
  default = {}
}

/******************************************
  Details of cloud flare configurations
 *****************************************/

variable "cloudflare_api_token_secret_name" {
  type        = string
  description = "The name of the GCP Secret Manager secret containing the Cloudflare API token."
}

variable "cloudflare_zone_id" {
  type        = string
  description = "Cloudflare zone id"
}
