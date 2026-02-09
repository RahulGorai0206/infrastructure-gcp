enable_postgresql_instance = true
host_project_id            = "rahul-management"
vpc_name                   = "prod-us-main-vpc"
project_id                 = "rahul-production-us"

service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

create_timeout = "1h"

postgresql_instance = {
  postgres_prod = {
    instance_name                            = "postgres-prod"
    deletion_protection                      = true
    deletion_protection_enabled              = true
    read_replica_deletion_protection_enabled = true
    database_version                         = "POSTGRES_16"
    region                                   = "us-east4"
    zone                                     = "us-east4-c"
    tier                                     = "db-perf-optimized-N-16"
    edition                                  = "ENTERPRISE_PLUS"
    assign_public_ip                         = false
    require_ssl                              = false
    availability_type                        = "REGIONAL"
    disk_type                                = "PD_SSD"
    disk_size                                = 1191
    disk_autoresize                          = true
    maintenance_window_hour                  = 0
    maintenance_window_day                   = 7
    maintenance_window_update_track          = "stable"
    data_cache_config                        = { data_cache_enabled = true }
    enable_google_ml_integration             = true
    retain_backups_on_delete                 = true
    backup_enable                            = true
    binary_log_enabled                       = false
    start_time                               = "08:03"
    location                                 = "us-east4"
    transaction_log_retention_days           = "14"
    retained_backups                         = 15
    retention_unit                           = "COUNT"
    point_in_time_recovery_enabled           = true
    allocated_ip_range_name                  = "prod-us-sql-01-psa"
    enable_default_db                        = false
    enable_default_user                      = false
    user_name                                = null
    user_labels = {
      billing_purpose   = "live_traffic"
      goog-dms-instance = "true"
    }
    database_flags = [
      { name = "cloudsql.enable_index_advisor", value = "on" },
      { name = "cloudsql.iam_authentication", value = "on" },
      { name = "log_statement", value = "ddl" },
      { name = "max_wal_senders", value = "35" },
      { name = "max_replication_slots", value = "35" },
      { name = "cloudsql.logical_decoding", value = "on" },
      { name = "cloudsql.enable_pg_hint_plan", value = "on" },
      { name = "checkpoint_completion_target", value = "0.9" },
      { name = "pgaudit.role", value = "gcp_pgaudit" },
      { name = "pgaudit.log", value = "ddl,write" },
      { name = "cloudsql.enable_pg_cron", value = "on" },
      { name = "max_worker_processes", value = "17" }
    ]
    read_replicas = [
      {
        name                        = "0"
        name_override               = "postgres-prod-replica"
        instance_type               = "READ_POOL_INSTANCE"
        tier                        = "db-perf-optimized-N-2"
        edition                     = "ENTERPRISE_PLUS"
        availability_type           = "ZONAL"
        zone                        = "us-east4-c"
        disk_type                   = "PD_SSD"
        disk_size                   = "1000"
        disk_autoresize             = true
        read_pool_auto_scale_config = { enabled = true, min_node_count = 1, max_node_count = 4 }
        user_labels = {
          billing_purpose   = "live_traffic"
          goog-dms-instance = "true"
        }
        database_flags = [
          { name = "cloudsql.iam_authentication", value = "on" },
          { name = "log_statement", value = "ddl" },
          { name = "max_replication_slots", value = "35" },
          { name = "cloudsql.enable_pg_hint_plan", value = "on" },
          { name = "checkpoint_completion_target", value = "0.9" },
          { name = "pgaudit.role", value = "gcp_pgaudit" },
          { name = "pgaudit.log", value = "ddl,write" },
          { name = "cloudsql.enable_pg_cron", value = "on" },
          { name = "max_wal_senders", value = "35" },
          { name = "cloudsql.logical_decoding", value = "on" },
          { name = "max_worker_processes", value = "17" }
        ]
        ip_configuration = {
          ipv4_enabled       = false
          private_network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
          allocated_ip_range = "prod-us-sql-01-psa"
        }
      }
    ]
  }
  scheduler_prod = {
    instance_name                   = "scheduler-prod"
    deletion_protection             = true
    deletion_protection_enabled     = true
    database_version                = "POSTGRES_16"
    region                          = "us-east4"
    zone                            = "us-east4-a"
    tier                            = "db-custom-8-26624"
    edition                         = "ENTERPRISE"
    assign_public_ip                = false
    require_ssl                     = false
    availability_type               = "ZONAL"
    disk_type                       = "PD_SSD"
    disk_size                       = 100
    disk_autoresize                 = true
    maintenance_window_hour         = 0
    maintenance_window_day          = 7
    maintenance_window_update_track = "stable"
    backup_enable                   = true
    binary_log_enabled              = false
    start_time                      = "03:29"
    location                        = "us-east4"
    transaction_log_retention_days  = "7"
    retained_backups                = 7
    retention_unit                  = "COUNT"
    point_in_time_recovery_enabled  = false
    allocated_ip_range_name         = "prod-us-sql-01-psa"
    enable_default_db               = false
    enable_default_user             = false
    user_name                       = null
    user_labels = {
      billing_purpose   = "live_traffic"
      goog-dms-instance = "true"
    }
    database_flags = []
    read_replicas  = []
  }
}
