cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
service_project_id               = "rbn-development"

/******************************************
  Details of  MemoryStore Instance
 *****************************************/
project_id = "rbn-development"
vpc_name   = "projects/rahul-management/global/networks/dev-main-vpc"

redis_instances_config = {
  redis_02 = {
    instance_name           = "rahul-bots-staging"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "rahul-bots-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_03 = {
    instance_name           = "rahul-dash-stg"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_7_2"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "rahul-dash-stg"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_04 = {
    instance_name           = "rahul-rooms-staging"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "rahul-rooms-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_05 = {
    instance_name           = "rahul-staging-cache"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "rahul-staging-cache"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_06 = {
    instance_name           = "status-board-staging"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_7_2"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "status-board-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_07 = {
    instance_name           = "support-bot-stag"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "support-bot-stag"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_08 = {
    instance_name           = "unhealthy-calendars-staging"
    tier                    = "BASIC"
    memory_size_gb          = 7
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "unhealthy-calendars-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  },
  redis_09 = {
    instance_name           = "webhooks-staging"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_5_0"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "webhooks-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
  redis_10 = {
    instance_name           = "api-staging"
    tier                    = "STANDARD_HA"
    memory_size_gb          = 5
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_ENABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "dev-redis-01-psa"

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
      env        = "dev"
      app        = "api-staging"
      created_by = "terraform"
    }
    region      = "us-east4"
    location_id = "us-east4-a"
  }
}
