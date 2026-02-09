project_id = "rahul-production-us"
# vpc_network = "prod-us-main-vpc"
region = "us-east4"

service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

mysql_instance = {
  mysql_prod = {
    region                                   = "us-east4"
    instance_name                            = "mysql-prod"
    manage_root_password                     = false
    enable_default_user                      = false
    tier                                     = "db-perf-optimized-N-16"
    zone                                     = "us-east4-c"
    availability_type                        = "REGIONAL"
    deletion_protection                      = true
    deletion_protection_enabled              = false
    read_replica_deletion_protection_enabled = false
    database_version                         = "MYSQL_8_0"
    disk_size                                = "3000"
    disk_type                                = "PD_SSD"
    private_network                          = "projects/rahul-management/global/networks/prod-us-main-vpc"
    allocated_ip_range                       = "prod-us-sql-01-psa"
    maintenance_window_day                   = "7"
    maintenance_window_hour                  = "0"
    maintenance_window_update_track          = "stable"
    transaction_log_retention_days           = "14"
    data_cache_config                        = { data_cache_enabled = true }
    backup_configuration = {
      binary_log_enabled             = true
      enabled                        = true
      start_time                     = "17:49"
      transaction_log_retention_days = "14"
    }
    final_backup_config = {
      enabled        = false
      retention_days = 0
    }
    edition = "ENTERPRISE_PLUS"
    database_flags = [
      { name = "long_query_time", value = "1" },
      { name = "max_binlog_size", value = "134217728" },
      { name = "max_connections", value = "100000" },
      { name = "slow_query_log", value = "on" },
      { name = "event_scheduler", value = "on" },
      { name = "log_output", value = "FILE" },
      { name = "binlog_cache_size", value = "32768" },
      { name = "local_infile", value = "on" },
      { name = "innodb_adaptive_hash_index", value = "off" },
      { name = "cloudsql_iam_authentication", value = "on" },
      { name = "innodb_sync_spin_loops", value = "30" },
      { name = "max_allowed_packet", value = "67108863" },
      { name = "temptable_max_ram", value = "8589934592" },
      { name = "max_heap_table_size", value = "64000000" },
      { name = "optimizer_switch", value = "index_merge=on,index_merge_union=on,index_merge_sort_union=on,index_merge_intersection=on,engine_condition_pushdown=on,index_condition_pushdown=on,mrr=on,mrr_cost_based=on,block_nested_loop=on,batched_key_access=off,materialization=on,semijoin=on,loosescan=on,firstmatch=off,duplicateweedout=on,subquery_materialization_cost_based=on,use_index_extensions=on,condition_fanout_filter=on,derived_merge=on,use_invisible_indexes=on,skip_scan=on,hash_join=on,prefer_ordering_index=off,derived_condition_pushdown=on" },
      { name = "sql_mode", value = "NO_ENGINE_SUBSTITUTION" },
      { name = "table_open_cache", value = "25000" },
      { name = "default_password_lifetime", value = "0" },
      { name = "binlog_expire_logs_seconds", value = "259200" },
      { name = "explicit_defaults_for_timestamp", value = "on" }
    ]
    user_labels = {
      billing_purpose   = "live_traffic"
      goog-dms-instance = "true"
    }
    read_replicas = [
      {
        name                        = "0"
        name_override               = "mysql-prod-replica"
        tier                        = "db-perf-optimized-N-32"
        edition                     = "ENTERPRISE_PLUS"
        instance_type               = "READ_POOL_INSTANCE"
        availability_type           = "ZONAL"
        zone                        = "us-east4-c"
        disk_type                   = "PD_SSD"
        disk_size                   = "3000"
        disk_autoresize             = true
        read_pool_auto_scale_config = { enabled = true, min_node_count = 1, max_node_count = 4 }
        user_labels = {
          billing_purpose   = "live_traffic"
          goog-dms-instance = "true"
        }
        database_flags = [
          { name = "long_query_time", value = "1" },
          { name = "max_binlog_size", value = "134217728" },
          { name = "max_connections", value = "100000" },
          { name = "slow_query_log", value = "on" },
          { name = "event_scheduler", value = "on" },
          { name = "log_output", value = "FILE" },
          { name = "binlog_cache_size", value = "32768" },
          { name = "local_infile", value = "on" },
          { name = "innodb_adaptive_hash_index", value = "off" },
          { name = "cloudsql_iam_authentication", value = "on" },
          { name = "innodb_sync_spin_loops", value = "30" },
          { name = "max_allowed_packet", value = "67108863" },
          { name = "temptable_max_ram", value = "8589934592" },
          { name = "max_heap_table_size", value = "64000000" },
          { name = "optimizer_switch", value = "index_merge=on,index_merge_union=on,index_merge_sort_union=on,index_merge_intersection=on,engine_condition_pushdown=on,index_condition_pushdown=on,mrr=on,mrr_cost_based=on,block_nested_loop=on,batched_key_access=off,materialization=on,semijoin=on,loosescan=on,firstmatch=off,duplicateweedout=on,subquery_materialization_cost_based=on,use_index_extensions=on,condition_fanout_filter=on,derived_merge=on,use_invisible_indexes=on,skip_scan=on,hash_join=on,prefer_ordering_index=off,derived_condition_pushdown=on" },
          { name = "sql_mode", value = "NO_ENGINE_SUBSTITUTION" },
          { name = "table_open_cache", value = "25000" },
          { name = "default_password_lifetime", value = "0" },
          { name = "binlog_expire_logs_seconds", value = "259200" },
          { name = "explicit_defaults_for_timestamp", value = "on" }
        ]
        ip_configuration = {
          ipv4_enabled       = false
          private_network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
          allocated_ip_range = "prod-us-sql-01-psa"
        }
      }
    ]
  }
}
