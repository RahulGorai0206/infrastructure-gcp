service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "insights-warehouse-data-sync"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "insights-warehouse-data-sync",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------


service_account_configs = {
  insights-warehouse-data-sync = {
    service_account_name = "insights-warehouse-data-sync"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "insights-warehouse-data-sync",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

storage_bucket_iam_bindings = {
  "warehouse_data_sync_can_read_bucket" = {
    service_account_key = "insights-warehouse-data-sync",
    bucket_name         = "insights-warehouse-data-sync",
    role                = "roles/storage.objectUser"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-insights-warehouse-data-sync-us-east4" = {
    name                          = "insights-warehouse-data-sync-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "insights-warehouse-data-sync"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-warehouse-data-sync/insights-warehouse-data-sync:staging"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "insights-warehouse-data-sync"
        secret = {
          secret_name = "insights-warehouse-data-sync"
          items = [{
            path    = "insights-warehouse-data-sync.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-warehouse-data-sync"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
    ]

    exec = true
    labels = {
      environment = "dev",
      purpose     = "insights-warehouse-data-sync",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-warehouse-data-sync@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

# Add this once we figure out how often we want insights-warehouse-data-sync to run
# scheduler_jobs = {
#   "dev-insights-warehouse-data-sync-us-east4" = {
#     name                  = "insights-warehouse-data-sync-scheduler"
#     region                = "us-east4"
#     target_service_name   = "insights-warehouse-data-sync"
#     description           = "Scheduler for Insights Warehouse Data Sync"
#     schedule              = "0 0 * * *"
#     http_method           = "POST"
#     time_zone             = "America/New_York"
#     auth_method           = "OAUTH"
#     service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
#     oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
#   }
# }


secret_manager = {
  insights-warehouse-data-sync = {
    id = "insights-warehouse-data-sync"
    labels = {
      environment = "dev"
    }
  }
}

# ----------------------------------------------------
# GCS Buckets ---
# ----------------------------------------------------

gcs_bucket = {
  insights-warehouse-data-sync = {
    app_name           = "insights-warehouse-data-sync"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "insights-warehouse-data-sync"
      region      = "us-east4"
    }
    retention_policy = null
    iam_members      = []
  }
}
