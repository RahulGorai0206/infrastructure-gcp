variable "project_id" {
  type        = string
  description = "The project to setup cloudsql mysql on"
}

variable "region" {
  type        = string
  description = "The region to setup cloudsql mysql in"
}

variable "mysql_instance" {
  description = "Configuration for MySQL instances."
  type = map(object({
    instance_name                            = string
    manage_root_password                     = optional(bool, true)
    enable_default_user                      = optional(bool, false)
    deletion_protection                      = bool
    deletion_protection_enabled              = optional(bool, true)
    read_replica_deletion_protection_enabled = optional(bool, true)
    database_version                         = string
    enable_default_db                        = optional(string, false)
    region                                   = string
    zone                                     = string
    edition                                  = string
    connection_pooling_enabled               = optional(bool, false)
    tier                                     = string
    availability_type                        = string
    disk_type                                = string
    disk_size                                = number
    maintenance_window_hour                  = number
    maintenance_window_day                   = number
    maintenance_window_update_track          = string
    private_network                          = string
    allocated_ip_range                       = string
    user_labels                              = map(any)
    database_flags = list(object({
      name  = string
      value = string
    }))
    transaction_log_retention_days = string
    backup_configuration = optional(object({
      binary_log_enabled             = bool
      enabled                        = bool
      start_time                     = string
      transaction_log_retention_days = string
    }))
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
