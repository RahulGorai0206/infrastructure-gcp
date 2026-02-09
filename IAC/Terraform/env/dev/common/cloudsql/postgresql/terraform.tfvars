/**
 * Copyright 2023 Google LLC
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

enable_postgresql_instance = true
host_project_id            = "rahul-management"
vpc_name                   = "dev-main-vpc"
project_id                 = "rbn-development"

# PostgreSQL IAM Groups for Cloud SQL authentication
postgres_iam_group_emails = [
  "devpgrous@rahul.com",
  "devpgrwus@rahul.com"
]

/******************************************
  Details of Cloud SQL Postgresql Instance
 *****************************************/


create_timeout = "1h"
postgresql_instance = {
  postgresql_common_service_01 = {
    enable_default_db          = false
    enable_default_user        = false
    user_name                  = null
    instance_name              = "dev-us-east4-postgresql-01"
    deletion_protection        = true
    assign_public_ip           = false ## Always be FALSE due to Org Policy
    require_ssl                = false
    database_version           = "POSTGRES_16"
    region                     = "us-east4"
    zone                       = "us-east4-a"
    edition                    = "ENTERPRISE_PLUS"
    tier                       = "db-perf-optimized-N-2"
    availability_type          = "ZONAL"
    disk_type                  = "PD_SSD"
    disk_size                  = 50
    disk_autoresize            = true
    connection_pooling_enabled = true
    connection_pool_flags = [
      {
        name  = "max_prepared_statements"
        value = "10"
      }
    ]
    maintenance_window_hour         = null
    maintenance_window_day          = 7
    maintenance_window_update_track = "stable"
    backup_enable                   = true
    binary_log_enabled              = false ## Binary Log cannot be enabled for PostgreSQL         
    start_time                      = "20:30"
    location                        = null
    data_cache_enabled              = true
    transaction_log_retention_days  = 14
    retained_backups                = 15
    retention_unit                  = null
    point_in_time_recovery_enabled  = false
    associated_networks             = ["projects/rahul-management/global/networks/dev-main-vpc"]
    allocated_ip_range_name         = "dev-sql-01-psa"
    user_labels = {
      "goog-dms-instance" = "true"
    }
    database_flags = [{
      name  = "cloudsql.enable_pgaudit"
      value = "on"
      },
      {
        name  = "pgaudit.log"
        value = "all"
      },
      {
        name  = "cloudsql.enable_pg_cron"
        value = "on"
      },
      {
        name  = "effective_cache_size"
        value = "1192755"
      },
      {
        name  = "maintenance_work_mem"
        value = "263168"
      },
      {
        name  = "shared_buffers"
        value = "1022361"
      },
      {
        name  = "max_wal_senders"
        value = "30"
      },
      {
        name  = "cloudsql.logical_decoding"
        value = "on"
      },
      {
        name  = "max_replication_slots"
        value = "30"
      },
    ]
  }
}

# Hostname for cloudflare DNS A record

postgresql_dns_hostname = "postgres-db.rahuldev.co"
