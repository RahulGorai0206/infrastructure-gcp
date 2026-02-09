project_id  = "rbn-development"
vpc_network = "dev-main-vpc"
region      = "us-east4"

# IAM Groups for Cloud SQL authentication
mysql_iam_group_emails = [
  "devmysqlrous@rahul.com",
  "devmysqlrwus@rahul.com"
]


mysql_instance = {
  mysql_01 = {
    region                          = "us-east4"
    instance_name                   = "dev-us-east4-mysql-01"
    tier                            = "db-perf-optimized-N-2"
    zone                            = "us-east4-a"
    availability_type               = "ZONAL"
    deletion_protection             = true
    database_version                = "MYSQL_8_0"
    disk_size                       = "50"
    disk_type                       = "PD_SSD"
    private_network                 = "projects/rahul-management/global/networks/dev-main-vpc"
    allocated_ip_range              = "dev-sql-01-psa"
    maintenance_window_day          = "7"
    maintenance_window_hour         = "12"
    connection_pooling_enabled      = true
    maintenance_window_update_track = "stable"
    transaction_log_retention_days  = "14"
    start_time                      = "21:42"
    database_flags = [
      {
        name  = "log_queries_not_using_indexes"
        value = "on"
      },
      {
        name  = "activate_all_roles_on_login"
        value = "off"
      },
      {
        name  = "binlog_expire_logs_seconds"
        value = "259200"
      },
      {
        name  = "explicit_defaults_for_timestamp"
        value = "on"
      },
      {
        name  = "interactive_timeout"
        value = "28800"
      },
      {
        name  = "internal_tmp_mem_storage_engine"
        value = "MEMORY"
      },
      {
        name  = "join_buffer_size"
        value = "64000000"
      },
      {
        name  = "long_query_time"
        value = "0.5"
      },
      {
        name  = "max_allowed_packet"
        value = "67108864"
      },
      {
        name  = "max_connections"
        value = "12000"
      },
      {
        name  = "max_heap_table_size"
        value = "64000000"
      },
      {
        name  = "max_prepared_stmt_count"
        value = "32764"
      },
      {
        name  = "myisam_sort_buffer_size"
        value = "134217728"
      },
      {
        name  = "optimizer_switch"
        value = "index_merge=on,index_merge_union=on,index_merge_sort_union=on,index_merge_intersection=on,engine_condition_pushdown=on,index_condition_pushdown=on,mrr=on,mrr_cost_based=on,block_nested_loop=on,batched_key_access=off,materialization=on,semijoin=on,loosescan=on,firstmatch=off,duplicateweedout=on,subquery_materialization_cost_based=on,use_index_extensions=on,condition_fanout_filter=on,derived_merge=on,use_invisible_indexes=on,skip_scan=on,hash_join=on,prefer_ordering_index=off,derived_condition_pushdown=on"
      },
      {
        name  = "read_buffer_size"
        value = "8388608"
      },
      {
        name  = "read_rnd_buffer_size"
        value = "33554432"
      },
      {
        name  = "slow_query_log"
        value = "on"
      },
      {
        name  = "sort_buffer_size"
        value = "335544320"
      },
      {
        name  = "sql_mode"
        value = "NO_ENGINE_SUBSTITUTION"
      },
      {
        name  = "table_open_cache"
        value = "15000"
      },
      {
        name  = "temptable_max_mmap"
        value = "8589934592"
      },
      {
        name  = "temptable_max_ram"
        value = "8589934592"
      },
      {
        name  = "thread_stack"
        value = "10485760"
      },
      {
        name  = "tmp_table_size"
        value = "67108864"
      },
      {
        name  = "wait_timeout"
        value = "28800"
      }
    ]
    insights_config = {
      query_plans_per_minute  = 20
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = true
    }
    user_labels = {
      environment       = "dev"
      purpose           = "dev-mysql"
      region            = "us-east4"
      goog-dms-instance = "true"
    }
    immutable_tags = true
  }
}


# Hostname for cloudflare DNS A record

mysql_primary_hostname = "mysql-db.rahuldev.co"
mysql_replica_hostname = "mysql-db-ro.rahuldev.co"


read_replicas = [
  {
    name_override     = "dev-us-east4-mysql-01-replica"
    instance_type     = "READ_POOL_INSTANCE"
    name              = ""
    tier              = "db-perf-optimized-N-2"
    zone              = "us-east4-a"
    availability_type = "ZONAL"
    disk_type         = "PD_SSD"
    disk_size         = 50
    user_labels = {
      environment       = "dev"
      purpose           = "dev-mysql"
      region            = "us-east4"
      goog-dms-instance = "true"
    }
    database_flags = [
      {
        name  = "max_allowed_packet"
        value = "67108864"
      },
      {
        name  = "max_connections"
        value = "12000"
      },
      {
        name  = "max_heap_table_size"
        value = "64000000"
      },
      {
        name  = "sql_mode"
        value = "NO_ENGINE_SUBSTITUTION"
      },
      {
        name  = "table_open_cache"
        value = "15000"
      },
      {
        name  = "tmp_table_size"
        value = "67108864"
      },
      {
        name  = "read_buffer_size"
        value = "8388608"
      },
      {
        name  = "read_rnd_buffer_size"
        value = "33554432"
      }
    ]
    ip_configuration = {
      ipv4_enabled    = false
      private_network = "projects/rahul-management/global/networks/dev-main-vpc"
      #allocated_ip_range  = "dev-sql-01-psa"
      authorized_networks = []
    }
    insights_config = {
      query_plans_per_minute  = 5
      query_string_length     = 1024
      record_application_tags = true
      record_client_address   = true
    }
    location_preference = []
  }
]
