/******************************************
  Project Variables
*******************************************/

variable "service_project_id" {
  type = string
}

variable "host_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}


/******************************************
  Artifact Registry Variables
*******************************************/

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
    secret_name         = string
    role                = string
    service_account_key = string
  }))
  default = {}
}

variable "cloud_run_job_iam_bindings" {
  description = "A map to grant specific roles on Cloud Run jobs to service accounts."
  type = map(object({
    service_account_key = string
    target_job_key      = string
    role                = string
  }))
  default = {}
}


variable "storage_bucket_iam_bindings" {
  description = "A map to grant specific roles on GCS buckets to service accounts."
  type = map(object({
    service_account_key = string
    bucket_name         = string
    role                = string
  }))
  default = {}
}

/******************************************
  Cloud Run Job Variables
*******************************************/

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

/******************************************
  Cloud Scheduler Variables
*******************************************/

variable "scheduler_jobs" {
  description = "Map of Cloud Scheduler job configurations."
  type = map(object({
    name                  = string
    region                = string
    target_service_name   = string
    description           = optional(string)
    schedule              = string
    http_method           = optional(string, "POST")
    time_zone             = optional(string, "America/New_York")
    auth_method           = optional(string, "OAUTH")
    service_account_email = optional(string)
    oauth_scope           = optional(string, "https://www.googleapis.com/auth/cloud-platform")
    oidc_audience         = optional(string)
    attempt_deadline      = optional(string, "300s")
    retry_count           = optional(number, 3)
    http_body             = optional(string, "{}")
  }))
  default = {}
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


