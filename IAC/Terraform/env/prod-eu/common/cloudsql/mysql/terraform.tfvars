project_id  = "rahul-production-eu"
vpc_network = "prod-eu-main-vpc"
region      = "europe-west3"

cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
service_project_id               = "rahul-production-eu"

# IAM Groups for Cloud SQL authentication
mysql_iam_group_emails = [
  "prodmysqlroeu@rahul.com",
  "prodmysqlrweu@rahul.com"
]

mysql_instance = {
  mysql_02 = {
    region                          = "europe-west3"
    instance_name                   = "mysql-prod"
    tier                            = "db-perf-optimized-N-2"
    zone                            = "europe-west3-a"
    edition                         = "ENTERPRISE_PLUS"
    availability_type               = "REGIONAL"
    deletion_protection             = true
    database_version                = "MYSQL_8_0_41"
    connection_pooling_enabled      = true
    disk_size                       = "20"
    disk_type                       = "PD_SSD"
    private_network                 = "projects/rahul-management/global/networks/prod-eu-main-vpc"
    allocated_ip_range              = null
    maintenance_window_day          = "7"
    maintenance_window_hour         = "12"
    maintenance_window_update_track = "stable"
    transaction_log_retention_days  = "14"
    database_flags = [
      {
        name  = "sql_mode"
        value = "NO_ENGINE_SUBSTITUTION"
      },
      {
        name  = "long_query_time"
        value = "1"
      },
      {
        name  = "slow_query_log"
        value = "on"
      },
      {
        name  = "max_connections"
        value = "2000"
      },
      {
        name  = "binlog_expire_logs_seconds"
        value = "259200"
      },
      {
        name  = "table_open_cache"
        value = "4000"
      },
      {
        name  = "max_allowed_packet"
        value = "67108864"
      },
      {
        name  = "event_scheduler"
        value = "on"
      },
      {
        name  = "optimizer_switch"
        value = "index_merge=on,index_merge_union=on,index_merge_sort_union=on,index_merge_intersection=on,engine_condition_pushdown=on,index_condition_pushdown=on,mrr=on,mrr_cost_based=on,block_nested_loop=on,batched_key_access=off,materialization=on,semijoin=on,loosescan=on,firstmatch=off,duplicateweedout=on,subquery_materialization_cost_based=on,use_index_extensions=on,condition_fanout_filter=on,derived_merge=on,use_invisible_indexes=on,skip_scan=on,hash_join=on,prefer_ordering_index=off,derived_condition_pushdown=on"
      },
      {
        name  = "explicit_defaults_for_timestamp"
        value = "on"
      },
      {
        name  = "innodb_adaptive_hash_index"
        value = "off"
      },
      {
        name  = "innodb_sync_spin_loops"
        value = "30"
      },
      {
        name  = "binlog_cache_size"
        value = "32768"
      },
      {
        name  = "default_password_lifetime"
        value = "0"
      },
      {
        name  = "key_buffer_size"
        value = "16777216"
      },
      {
        name  = "local_infile"
        value = "on"
      },
      {
        name  = "log_output"
        value = "FILE"
      },
      {
        name  = "max_binlog_size"
        value = "134217728"
      },
      {
        name  = "read_buffer_size"
        value = "262144"
      },
      {
        name  = "read_rnd_buffer_size"
        value = "524288"
      }
    ]
    user_labels = {
      environment       = "prod-eu"
      purpose           = "prod-eu-mysql"
      region            = "europe-west3"
      goog-dms-instance = "true"
    }
    immutable_tags = true
    final_backup_config = {
      enabled        = true
      retention_days = 7
    }
    insights_config = {
      query_plans_per_minute  = 5
      query_string_length     = 1024
      record_application_tags = false
      record_client_address   = false
    }
    read_replicas = [
      {
        name_override     = "mysql-prod-replica-01"
        name              = ""
        tier              = "db-perf-optimized-N-2"
        zone              = "europe-west3-b"
        edition           = "ENTERPRISE_PLUS"
        instance_type     = "READ_POOL_INSTANCE"
        node_count        = 1
        availability_type = "ZONAL"
        disk_size         = "20"
        disk_type         = "PD_SSD"
        disk_autoresize   = true
        database_flags = [
          {
            name  = "sql_mode"
            value = "NO_ENGINE_SUBSTITUTION"
          },
          {
            name  = "long_query_time"
            value = "1"
          },
          {
            name  = "slow_query_log"
            value = "on"
          },
          {
            name  = "max_connections"
            value = "2000"
          },
          {
            name  = "binlog_expire_logs_seconds"
            value = "259200"
          },
          {
            name  = "table_open_cache"
            value = "4000"
          },
          {
            name  = "max_allowed_packet"
            value = "67108864"
          },
          {
            name  = "event_scheduler"
            value = "on"
          },
          {
            name  = "optimizer_switch"
            value = "index_merge=on,index_merge_union=on,index_merge_sort_union=on,index_merge_intersection=on,engine_condition_pushdown=on,index_condition_pushdown=on,mrr=on,mrr_cost_based=on,block_nested_loop=on,batched_key_access=off,materialization=on,semijoin=on,loosescan=on,firstmatch=off,duplicateweedout=on,subquery_materialization_cost_based=on,use_index_extensions=on,condition_fanout_filter=on,derived_merge=on,use_invisible_indexes=on,skip_scan=on,hash_join=on,prefer_ordering_index=off,derived_condition_pushdown=on"
          },
          {
            name  = "explicit_defaults_for_timestamp"
            value = "on"
          },
          {
            name  = "innodb_adaptive_hash_index"
            value = "off"
          },
          {
            name  = "innodb_sync_spin_loops"
            value = "30"
          },
          {
            name  = "binlog_cache_size"
            value = "32768"
          },
          {
            name  = "default_password_lifetime"
            value = "0"
          },
          {
            name  = "key_buffer_size"
            value = "16777216"
          },
          {
            name  = "local_infile"
            value = "on"
          },
          {
            name  = "log_output"
            value = "FILE"
          },
          {
            name  = "max_binlog_size"
            value = "134217728"
          },
          {
            name  = "read_buffer_size"
            value = "262144"
          },
          {
            name  = "read_rnd_buffer_size"
            value = "524288"
          },
          {
            name  = "cloudsql_iam_authentication"
            value = "on"
          }
        ],
        user_labels = {
          environment       = "prod-eu"
          purpose           = "prod-eu-mysql-read-replica"
          region            = "europe-west3"
          goog-dms-instance = "true"
        },
        ip_configuration = {
          ipv4_enabled        = false
          private_network     = "projects/rahul-management/global/networks/prod-eu-main-vpc"
          authorized_networks = []
          allocated_ip_range  = "prod-eu-sql-01-psa"
        },
        insights_config = {
          query_plans_per_minute  = 5
          query_string_length     = 1024
          record_application_tags = true
          record_client_address   = true
        }
        location_preference = []
      }
    ]
  }
}
