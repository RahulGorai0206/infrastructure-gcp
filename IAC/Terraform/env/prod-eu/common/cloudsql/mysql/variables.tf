variable "project_id" {
  type        = string
  description = "The project to setup cloudsql mysql on"
}

variable "vpc_network" {
  description = "Name of the VPC network to peer."
  type        = string
}

variable "region" {
  type        = string
  description = "The region to setup cloudsql mysql in"
}

variable "mysql_instance" {
  type = map(object({
    instance_name                   = string
    deletion_protection             = bool
    database_version                = string
    enable_default_db               = optional(string, false)
    region                          = string
    zone                            = string
    edition                         = string
    connection_pooling_enabled      = optional(bool, false)
    tier                            = string
    availability_type               = string
    disk_type                       = string
    disk_size                       = number
    maintenance_window_hour         = number
    maintenance_window_day          = number
    maintenance_window_update_track = string
    private_network                 = string
    allocated_ip_range              = string
    user_labels                     = map(any)
    database_flags = list(object({
      name  = string
      value = string
    }))
    transaction_log_retention_days = string
    insights_config = optional(object({
      query_plans_per_minute  = number
      query_string_length     = number
      record_application_tags = bool
      record_client_address   = bool
    }))
    final_backup_config = optional(object({
      enabled        = optional(bool, false)
      retention_days = optional(number)
    }))
    read_replicas = optional(list(object({
      name                  = string
      name_override         = optional(string)
      tier                  = optional(string)
      edition               = optional(string)
      instance_type         = optional(string)
      availability_type     = optional(string)
      zone                  = optional(string)
      disk_type             = optional(string)
      disk_autoresize       = optional(bool)
      disk_autoresize_limit = optional(number)
      node_count            = optional(number)
      disk_size             = optional(string)
      user_labels           = map(string)
      database_flags = list(object({
        name  = string
        value = string
      }))
      backup_configuration = optional(object({
        binary_log_enabled             = bool
        transaction_log_retention_days = string
      }))
      insights_config = optional(object({
        query_plans_per_minute  = number
        query_string_length     = number
        record_application_tags = bool
        record_client_address   = bool
      }))
      ip_configuration = object({
        authorized_networks                           = optional(list(map(string)), [])
        ipv4_enabled                                  = optional(bool)
        private_network                               = optional(string)
        ssl_mode                                      = optional(string)
        allocated_ip_range                            = optional(string)
        enable_private_path_for_google_cloud_services = optional(bool, false)
        psc_enabled                                   = optional(bool, false)
        psc_allowed_consumer_projects                 = optional(list(string), [])
      })
      encryption_key_name = optional(string)
      data_cache_enabled  = optional(bool)
    })), [])
  }))
  default = {
    mysql = {
      instance_name                   = ""
      deletion_protection             = true
      database_version                = ""
      enable_default_db               = false
      edition                         = ""
      connection_pooling_enabled      = false
      region                          = ""
      zone                            = ""
      tier                            = ""
      availability_type               = "REGIONAL"
      disk_type                       = "PD_SSD"
      disk_size                       = 10
      maintenance_window_hour         = 12
      maintenance_window_day          = 7
      maintenance_window_update_track = "stable"
      transaction_log_retention_days  = 7
      private_network                 = ""
      allocated_ip_range              = ""
      user_labels                     = {}
      insights_config                 = null
      database_flags                  = []
      read_replicas                   = []
    }
  }
}

variable "connector_enforcement" {
  description = "Enforce that clients use the connector library"
  type        = bool
  default     = false
}

variable "enable_dataplex_integration" {
  description = "Enable database Dataplex integration"
  type        = bool
  default     = false
}

# variable "read_replicas" {
#   description = "List of read replicas to create. Encryption key is required for replica in different region. For replica in same region as master set encryption_key_name = null"
#   type = list(object({
#     name                  = string
#     name_override         = optional(string)
#     tier                  = optional(string)
#     edition               = optional(string)
#     instance_type         = optional(string)
#     availability_type     = optional(string)
#     zone                  = optional(string)
#     disk_type             = optional(string)
#     disk_autoresize       = optional(bool)
#     disk_autoresize_limit = optional(number)
#     node_count            = optional(number)
#     disk_size             = optional(string)
#     user_labels           = map(string)
#     database_flags = list(object({
#       name  = string
#       value = string
#     }))
#     backup_configuration = optional(object({
#       binary_log_enabled             = bool
#       transaction_log_retention_days = string
#     }))
#     insights_config = optional(object({
#       query_plans_per_minute  = number
#       query_string_length     = number
#       record_application_tags = bool
#       record_client_address   = bool
#     }))
#     ip_configuration = object({
#       authorized_networks                           = optional(list(map(string)), [])
#       ipv4_enabled                                  = optional(bool)
#       private_network                               = optional(string)
#       ssl_mode                                      = optional(string)
#       allocated_ip_range                            = optional(string)
#       enable_private_path_for_google_cloud_services = optional(bool, false)
#       psc_enabled                                   = optional(bool, false)
#       psc_allowed_consumer_projects                 = optional(list(string), [])
#     })
#     encryption_key_name = optional(string)
#     data_cache_enabled  = optional(bool)
#   }))
#   default = []
# }

variable "read_replica_name_suffix" {
  description = "The optional suffix to add to the read instance name"
  type        = string
  default     = ""
}

variable "db_charset" {
  description = "The charset for the default database"
  type        = string
  default     = ""
}

variable "db_collation" {
  description = "The collation for the default database. Example: 'utf8_general_ci'"
  type        = string
  default     = ""
}

variable "create_timeout" {
  description = "The optional timout that is applied to limit long database creates."
  type        = string
  default     = "30m"
}

variable "update_timeout" {
  description = "The optional timout that is applied to limit long database updates."
  type        = string
  default     = "30m"
}

variable "delete_timeout" {
  description = "The optional timout that is applied to limit long database deletes."
  type        = string
  default     = "30m"
}

variable "encryption_key_name" {
  description = "The full path to the encryption key used for the CMEK disk encryption"
  type        = string
  default     = null
}

variable "module_depends_on" {
  description = "List of modules or resources this module depends on."
  type        = list(any)
  default     = []
}

variable "read_replica_deletion_protection" {
  description = "Used to block Terraform from deleting replica SQL Instances."
  type        = bool
  default     = true
}

variable "enable_random_password_special" {
  description = "Enable special characters in generated random passwords."
  type        = bool
  default     = false
}

variable "enable_google_ml_integration" {
  description = "Enable database ML integration"
  type        = bool
  default     = false
}

variable "database_integration_roles" {
  description = "The roles required by default database instance service account for integration with GCP services"
  type        = list(string)
  default     = []
}

variable "iam_users" {
  description = "A list of IAM users to be created in your CloudSQL instance. iam.users.type can be CLOUD_IAM_USER, CLOUD_IAM_SERVICE_ACCOUNT, CLOUD_IAM_GROUP and is required for type CLOUD_IAM_GROUP (IAM groups)"
  type = list(object({
    id    = string,
    email = string,
    type  = optional(string)
  }))
  default = []
}

variable "mysql_iam_group_emails" {
  description = "The email addresses of the MySQL IAM groups to create for Cloud SQL IAM authentication"
  type        = list(string)
  default     = []
}

variable "cloudflare_api_token_secret_name" {
  type        = string
  sensitive   = true
  description = "The name of the GCP Secret Manager secret containing the Cloudflare API token."
}

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}
