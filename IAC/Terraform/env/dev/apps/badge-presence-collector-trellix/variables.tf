### Google Managed certificate

# variable "host_project_id" {
#   type        = string
#   description = "The Google Cloud project ID where the resources will be created."
# }

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "location" {
  type        = string
  description = "The location for the certificate resources. Must be 'global'."
  default     = "global"
}

# variable "certificate_name" {
#   type        = string
#   description = "A unique name for the certificate resource (e.g., 'my-prod-cert')."
# }

# variable "certificate_description" {
#   type        = string
#   description = "An optional description for the certificate."
#   default     = "Google Managed Certificate with DNS Authorization"
# }

# variable "domain_names" {
#   type        = list(string)
#   description = "A list of domain names to secure with the certificate (e.g., [\"www.example.com\", \"api.example.com\"])."
# }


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


variable "bucket_iam_binding" {
  description = "A map where the key is a unique identifier (e.g., bucket name) and the value is an object defining the bucket and the role for IAM binding."
  type = map(object({
    bucket = string
    role   = string
  }))
}


variable "cloud_run_jobs" {
  description = "Map of Cloud Run Job configurations."
  type = map(object({
    name                          = string
    location                      = string
    image                         = string
    argument                      = optional(list(string), [])
    cloud_run_deletion_protection = optional(bool, true)
    container_command             = optional(list(string), [])
    env_secret_vars = optional(list(object({
      name = string
      value_source = set(object({
        secret_key_ref = object({
          secret  = string
          version = optional(string, "latest")
        })
      }))
    })), [])
    env_vars = optional(list(object({
      value = string
      name  = string
    })), [])
    exec         = optional(bool, false)
    labels       = optional(map(string), {})
    launch_stage = optional(string, "")
    limits = optional(object({
      cpu    = optional(string)
      memory = optional(string)
    }))
    max_retries           = optional(number)
    parallelism           = optional(number)
    service_account_email = optional(string, "")
    task_count            = optional(number)
    timeout               = optional(string, "600s")
    volume_mounts = optional(list(object({
      name       = string
      mount_path = string
    })), [])
    volumes = optional(list(object({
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
    })), [])
    vpc_access = optional(object({
      connector = optional(string)
      egress    = optional(string)
      network_interfaces = optional(object({
        network    = optional(string)
        subnetwork = optional(string)
        tags       = optional(list(string))
      }), null)
    }), null)
  }))
  default = {}
}


variable "scheduler_jobs" {
  description = "A map of Cloud Scheduler jobs to create. The key is a logical name for the job."
  type = map(object({
    name                  = string
    region                = string
    target_service_name   = string
    schedule              = string
    http_method           = string
    http_body             = optional(string, "{}")
    description           = optional(string)
    time_zone             = optional(string)
    attempt_deadline      = optional(string)
    retry_count           = optional(number)
    auth_method           = optional(string, null)
    service_account_email = optional(string)
    oidc_audience         = optional(string)
    oauth_scope           = optional(string)
  }))
  default = {}
}

/******************************************
   Variables for GCS Bucket
  *****************************************/


variable "gcs_bucket" {
  description = "The details of the Cloud Storage Buckets."
  type = map(object({
    app_name           = string,
    location           = string,
    versioning         = bool,
    storage_class      = string,
    bucket_policy_only = bool,
    force_destroy      = bool,
    enable_neg         = bool,
    neg_default_port   = optional(string),
    port               = optional(string),
    labels             = map(string),
    data_locations     = list(string),
    retention_policy = object({
      is_locked        = bool
      retention_period = number
    })
    iam_members = optional(list(object({
      role   = string
      member = string
    })), [])
  }))
}
