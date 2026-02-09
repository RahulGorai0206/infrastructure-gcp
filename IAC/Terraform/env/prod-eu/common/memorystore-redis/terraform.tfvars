/******************************************
  Details of  MemoryStore Instance
 *****************************************/
project_id = "rahul-production-eu"
vpc_name   = "projects/rahul-management/global/networks/prod-eu-main-vpc"

cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
service_project_id               = "rahul-production-eu"

redis_instances_config = {
  redis_01 = {
    instance_name           = "api"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "api"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  },
  redis_03 = {
    instance_name           = "dashboard"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "dashboard"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  },
  redis_05 = {
    instance_name           = "graphql"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "graphql"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  },
  redis_06 = {
    instance_name           = "rooms-services"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "rooms-services"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  },
  redis_07 = {
    instance_name           = "unhealthy-calendars-production"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "unhealthy-calendars-production"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  },
  redis_08 = {
    instance_name           = "rahul-bots"
    tier                    = "BASIC"
    memory_size_gb          = 1
    redis_version           = "REDIS_6_X"
    connect_mode            = "PRIVATE_SERVICE_ACCESS"
    replica_count           = 1
    read_replicas_mode      = "READ_REPLICAS_DISABLED"
    auth_enabled            = false
    transit_encryption_mode = "DISABLED"
    reserved_ip_range       = "prod-eu-redis-01-psa"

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
      env        = "prod-eu"
      app        = "rahul-bots"
      created_by = "terraform"
    }
    region      = "europe-west3"
    location_id = "europe-west3-a"
  }
  # NOTE: To add new Redis instances, use use_module_dns = true
  # Example: See PR #XXX for redis_08 (rahul-bots)
}
