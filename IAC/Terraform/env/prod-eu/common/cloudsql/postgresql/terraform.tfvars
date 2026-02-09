enable_postgresql_instance = true
host_project_id            = "rahul-management"
vpc_name                   = "prod-eu-main-vpc"
project_id                 = "rahul-production-eu"

cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
service_project_id               = "rahul-production-eu"

# PostgreSQL IAM Groups for Cloud SQL authentication
postgres_iam_group_emails = [
  "prodpgroeu@rahul.com",
  "prodpgrweu@rahul.com"
]

create_timeout = "1h"
postgresql_instance = {
  postgresql_common_service_02 = {
    enable_default_db          = false
    enable_default_user        = false
    user_name                  = null
    instance_name              = "postgres-prod"
    deletion_protection        = true
    assign_public_ip           = false
    require_ssl                = false
    database_version           = "POSTGRES_16"
    region                     = "europe-west3"
    zone                       = "europe-west3-a"
    tier                       = "db-perf-optimized-N-2"
    edition                    = "ENTERPRISE_PLUS"
    connection_pooling_enabled = true
    connection_pool_flags = [
      {
        name  = "max_prepared_statements"
        value = "16"
      }
    ]
    availability_type               = "REGIONAL" # ZONAL or REGIONAL
    disk_type                       = "PD_SSD"
    disk_size                       = 100
    disk_autoresize                 = true
    maintenance_window_hour         = null
    maintenance_window_day          = 7
    maintenance_window_update_track = "stable"
    backup_enable                   = true
    binary_log_enabled              = false ## Binary Log cannot be enabled for PostgreSQL         
    start_time                      = "22:00"
    transaction_log_retention_days  = null
    retained_backups                = null
    retention_unit                  = null
    point_in_time_recovery_enabled  = true
    associated_networks             = ["projects/rahul-management/global/networks/prod-eu-main-vpc"]
    allocated_ip_range_name         = null
    database_flags = [
      {
        name  = "log_statement"
        value = "ddl"
      },
      {
        name  = "max_replication_slots"
        value = "32"
      },
      {
        name  = "cloudsql.logical_decoding"
        value = "on"
      },
      {
        name  = "pgaudit.log"
        value = "ddl,write"
      },
      {
        name  = "cloudsql.enable_pg_cron"
        value = "on"
      },
      {
        name  = "max_wal_senders"
        value = "32"
      },
      {
        name  = "effective_cache_size"
        value = "1468003"
      },
      {
        name  = "maintenance_work_mem"
        value = "263168"
      },
      {
        name  = "shared_buffers"
        value = "1258291"
      },
      {
        name  = "cloudsql.enable_index_advisor"
        value = "on"
      },
      {
        name  = "cloudsql.iam_authentication"
        value = "on"
      }
    ]
    backup_configuration = {
      enabled                        = "true"
      location                       = "eu"
      point_in_time_recovery_enabled = "false"
    }
    user_labels = {
      environment       = "prod-eu"
      purpose           = "prod-eu-postgresql"
      region            = "europe-west3"
      goog-dms-instance = "true"
    }
    final_backup_config = {
      enabled        = true
      retention_days = 7
    }
    read_replicas = [
      {
        name_override     = "postgres-prod-replica-01"
        name              = ""
        tier              = "db-perf-optimized-N-2"
        zone              = "europe-west3-b"
        edition           = "ENTERPRISE_PLUS"
        instance_type     = "READ_POOL_INSTANCE"
        node_count        = 1
        availability_type = "ZONAL"
        disk_size         = "100"
        disk_type         = "PD_SSD"
        disk_autoresize   = true

        database_flags = [
          {
            name  = "log_statement"
            value = "ddl"
          },
          {
            name  = "max_replication_slots"
            value = "32"
          },
          {
            name  = "cloudsql.logical_decoding"
            value = "on"
          },
          {
            name  = "pgaudit.log"
            value = "ddl,write"
          },
          {
            name  = "cloudsql.enable_pg_cron"
            value = "on"
          },
          {
            name  = "max_wal_senders"
            value = "32"
          },
          {
            name  = "effective_cache_size"
            value = "1468006"
          },
          {
            name  = "maintenance_work_mem"
            value = "263168"
          },
          {
            name  = "shared_buffers"
            value = "1258291"
          },
          {
            name  = "cloudsql.enable_index_advisor"
            value = "on"
          }
        ],

        user_labels = {
          environment       = "prod-eu"
          purpose           = "postgres-prod-read-replica"
          region            = "europe-west3"
          goog-dms-instance = "true"
        },

        ip_configuration = {
          ipv4_enabled        = false
          private_network     = "projects/rahul-management/global/networks/prod-eu-main-vpc"
          authorized_networks = []
          allocated_ip_range  = "prod-eu-sql-01-psa"
        }
        insights_config = {
          query_plans_per_minute  = 5
          query_string_length     = 1024
          record_application_tags = true
          record_client_address   = true
        }
      }
    ]
  }
}

