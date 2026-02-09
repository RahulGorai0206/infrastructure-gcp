/******************************************
  Details of  MemoryStore Instance
 *****************************************/
project_id = "rahul-production-us"
vpc_name   = "projects/rahul-management/global/networks/prod-us-main-vpc"

service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

redis_instances_config = {
  redis_03 = {
    instance_name           = "graphql"
    tier                    = "BASIC"
    memory_size_gb          = "13"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "graphql"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_05 = {
    instance_name           = "rahul-api-prod-cache"
    tier                    = "BASIC"
    memory_size_gb          = "27"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 2
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "rahul-api-prod-cache"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_06 = {
    instance_name           = "rahul-bots-prod"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "rahul-bots-prod"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_07 = {
    instance_name           = "rahul-dash-prod"
    tier                    = "BASIC"
    memory_size_gb          = "4"
    redis_version           = "REDIS_7_2"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "rahul-dash-prod"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_08 = {
    instance_name           = "rahul-prod-cache"
    tier                    = "BASIC"
    memory_size_gb          = "7"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "rahul-prod-cache"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_09 = {
    instance_name           = "rahul-rooms-prod"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "rahul-rooms-prod"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
  redis_10 = {
    instance_name           = "status-board-prod"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "status-board-prod"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
  redis_11 = {
    instance_name           = "support-bot-prod"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "support-bot-prod"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
  redis_12 = {
    instance_name           = "unhealthy-calendars-production"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 7
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "unhealthy-calendars-production"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
  redis_13 = {
    instance_name           = "webhooks-production"
    tier                    = "BASIC"
    memory_size_gb          = "1"
    redis_version           = "REDIS_5_0"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-us-redis-01-psa"

    maintenance_policy = {
      day = "SATURDAY"
      start_time = {
        hours   = 0
        minutes = 0
        seconds = 0
        nanos   = 0
      }
    }
    labels = {
      env        = "prod-us"
      app        = "webhooks-production"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
}
