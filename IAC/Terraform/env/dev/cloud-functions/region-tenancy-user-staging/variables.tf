variable "service_project_id" {
  description = "The ID of the GCP project where the Cloud Run services will be created."
  type        = string
}

variable "host_project_id" {
  description = "The project ID of the host project in a Shared VPC setup."
  type        = string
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
    service_scaling = optional(list(object({
      min_instance_count = optional(number)
    })), [])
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

# variable "create_static_ip" {
#   description = "If true, create a new static IP address for the load balancer."
#   type        = bool
#   default     = true
# }

# variable "existing_static_ip_address" {
#   description = "The self-link of an existing static IP address to use. Used if create_static_ip is false."
#   type        = string
#   default     = ""
# }

# variable "enable_http_to_https_redirect" {
#   description = "If true, create forwarding rules and proxies to redirect HTTP traffic to HTTPS."
#   type        = bool
#   default     = true
# }

variable "certificate_map_name" {
  description = "The name of the Certificate Manager map in the host project."
  type        = string
}

# variable "ssl_policy" {
#   description = "Optional self-link of an SSL policy to attach to the HTTPS proxy."
#   type        = string
#   default     = null
# }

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
    path_rules = list(object({
      paths       = list(string)
      backend_key = string
    }))
    path_redirects = list(object({
      source_paths  = list(string)
      redirect_path = string
    }))
    backend_bucket_paths = list(object({
      paths      = list(string)
      bucket_key = string
    }))
  }))
  default = []
}



/******************************************
  Details of Google Managed certs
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

variable "certificate_description" {
  type        = string
  description = "An optional description for the certificate."
  default     = "Google Managed Certificate with DNS Authorization"
}

variable "domain_names" {
  type        = list(string)
  description = "A list of domain names to secure with the certificate (e.g., [\"www.example.com\", \"api.example.com\"])."
}

/******************************************
 Details of Serverless Neg configurations
*****************************************/

variable "region" {
  description = "The GCP region where the Serverless NEGs will be created."
  type        = string
}

# variable "neg-name" {
#   description = "A base name to use as a prefix for all created Serverless NEGs."
#   type        = string
#   default     = ""
# }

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


