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

# variable "service_account_configs" {
#   description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
#   type = map(object({
#     service_account_name = string
#     project_level_roles  = list(string)

#     # If custom_role_id is null or omitted, no custom role will be created.
#     custom_role_id          = optional(string)
#     custom_role_permissions = optional(list(string), [])
#   }))
#   default = {}
# }

# variable "cloud_run" {
#   description = "The details of the Cloud Run"
#   type = map(object({
#     service_name                  = string,
#     location                      = string,
#     create_service_account        = bool,
#     service_account               = string,
#     cloud_run_deletion_protection = optional(bool),
#     ingress                       = string,
#     service_labels                = map(string),
#     vpc_access = optional(object({
#       connector = optional(string)
#       egress    = optional(string)
#       network_interfaces = optional(object({
#         network    = optional(string)
#         subnetwork = optional(string)
#         tags       = optional(list(string))
#       }))
#     })),
#     containers = list(object({
#       container_name       = optional(string, null)
#       container_image      = string
#       working_dir          = optional(string, null)
#       depends_on_container = optional(list(string), null)
#       container_args       = optional(list(string), null)
#       container_command    = optional(list(string), null)
#       env_vars             = optional(map(string), {})
#       env_secret_vars = optional(map(object({
#         secret  = string
#         version = string
#       })), {})
#       volume_mounts = optional(list(object({
#         name       = string
#         mount_path = string
#       })), [])
#       ports = optional(object({
#         name           = optional(string, "http1")
#         container_port = optional(number, 8080)
#       }), {})
#       resources = optional(object({
#         limits = optional(object({
#           cpu    = optional(string)
#           memory = optional(string)
#         }))
#         cpu_idle          = optional(bool, true)
#         startup_cpu_boost = optional(bool, false)
#       }), {})
#       startup_probe = optional(object({
#         failure_threshold     = optional(number, null)
#         initial_delay_seconds = optional(number, null)
#         timeout_seconds       = optional(number, null)
#         period_seconds        = optional(number, null)
#         http_get = optional(object({
#           path = optional(string)
#           port = optional(string)
#           http_headers = optional(list(object({
#             name  = string
#             value = string
#           })), [])
#         }), null)
#         tcp_socket = optional(object({
#           port = optional(number)
#         }), null)
#         grpc = optional(object({
#           port    = optional(number)
#           service = optional(string)
#         }), null)
#       }), null)
#       liveness_probe = optional(object({
#         failure_threshold     = optional(number, null)
#         initial_delay_seconds = optional(number, null)
#         timeout_seconds       = optional(number, null)
#         period_seconds        = optional(number, null)
#         http_get = optional(object({
#           path = optional(string)
#           port = optional(string)
#           http_headers = optional(list(object({
#             name  = string
#             value = string
#           })), null)
#         }), null)
#         tcp_socket = optional(object({
#           port = optional(number)
#         }), null)
#         grpc = optional(object({
#           port    = optional(number)
#           service = optional(string)
#         }), null)
#       }), null)
#     })),
#     max_instance_request_concurrency = optional(string, "80"),
#     scaling = object({
#       min_instance_count = optional(number, 1)
#       max_instance_count = optional(number, 5)
#     })
#   }))
# }

/****************************************/
# Secret Manager variables
/****************************************/

# variable "secret_manager" {
#   description = "The details of the Secret Manager."
#   type = map(object({
#     id     = string,
#     labels = map(string)

#   }))
#   default = {
#     secret_manager = {
#       id     = ""
#       labels = {}
#     }
#   }
# }
