variable "host_project_id" {
  description = "GCP Project ID of the Shared VPC host project."
  type        = string
}

variable "vpc_name" {
  description = "The name of the Shared VPC network in the host project."
  type        = string
}

variable "project_id" {
  description = "GCP Project ID in which the Cloud SQL resource will be provisioned (your service project)."
  type        = string
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID"
  type        = string
}

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "cloudflare_api_token_secret_name" {
  type        = string
  sensitive   = true
  description = "The name of the GCP Secret Manager secret containing the Cloudflare API token."
}

variable "create_timeout" {
  description = "Timeout for instance creation."
  type        = string
  default     = "30m"
}

variable "enable_postgresql_instance" {
  description = "Enable Postgresql instance creation."
  type        = bool
  default     = false
}

variable "postgresql_instance" {
  description = "Configuration for PostgreSQL instance."
  type = map(object({
    instance_name                            = string
    deletion_protection                      = bool
    deletion_protection_enabled              = optional(bool, true)
    read_replica_deletion_protection_enabled = optional(bool, false)
    retain_backups_on_delete                 = optional(bool, false)
    database_version                         = string
    region                                   = string
    zone                                     = string
    tier                                     = string
    connection_pooling_enabled               = optional(bool, false)
    connection_pool_flags                    = optional(list(object({ name = string, value = string })), [])
    edition                                  = string
    assign_public_ip                         = bool
    require_ssl                              = bool
    availability_type                        = string
    disk_type                                = string
    disk_size                                = number
    disk_autoresize                          = bool
    maintenance_window_hour                  = number
    maintenance_window_day                   = number
    maintenance_window_update_track          = string
    user_labels                              = map(string)
    database_flags = list(object({
      name  = string
      value = string
    }))
    backup_enable                  = bool
    binary_log_enabled             = bool
    start_time                     = optional(string)
    location                       = optional(string)
    transaction_log_retention_days = string
    retained_backups               = number
    retention_unit                 = string
    point_in_time_recovery_enabled = bool
    allocated_ip_range_name        = string
    enable_default_db              = bool
    enable_default_user            = bool
    user_name                      = string
    final_backup_config = optional(object({
      enabled        = optional(bool, false)
      retention_days = optional(number)
    }))
    read_replicas = optional(list(object({
      name                  = optional(string)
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
    postgresql = {
      instance_name                   = ""
      deletion_protection             = true
      deletion_protection_enabled     = true
      database_version                = ""
      region                          = ""
      zone                            = ""
      tier                            = ""
      edition                         = "ENTERPRISE_PLUS"
      assign_public_ip                = false
      require_ssl                     = false
      availability_type               = "REGIONAL"
      disk_type                       = "PD_SSD"
      disk_size                       = 10
      disk_autoresize                 = false
      maintenance_window_hour         = 12
      maintenance_window_day          = 7
      maintenance_window_update_track = "stable"
      location                        = "us-east4"
      transaction_log_retention_days  = 7
      retained_backups                = 7
      retention_unit                  = null
      backup_enable                   = true
      binary_log_enabled              = false
      point_in_time_recovery_enabled  = false
      start_time                      = ""
      user_labels                     = {}
      database_flags                  = []
      connection_pooling_enabled      = false
      connection_pool_flags           = []
      allocated_ip_range_name         = null
      enable_default_db               = false
      enable_default_user             = false
      user_name                       = "postgres"
      final_backup_config             = {}
      read_replicas                   = []
    }
  }
}
