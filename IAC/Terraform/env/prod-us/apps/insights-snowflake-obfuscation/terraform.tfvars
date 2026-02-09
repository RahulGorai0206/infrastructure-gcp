service_project_id = "rahul-production-us"

/******************************************
  Details of Artifact Repository
 *****************************************/


# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------


service_account_configs = {
  insights-snowflake-obfuscation = {
    service_account_name = "insights-snowflake-obfuscation"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_insights-snowflake-obfuscation",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "prod-us-insights-snowflake-obfuscation-us-east4" = {
    name                          = "insights-snowflake-obfuscation-job"
    datadog_service_name          = "insights-snowflake-obfuscation"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-snowflake-obfuscation/insights-snowflake-obfuscation:production"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "insights-snowflake-obfuscation"
        secret = {
          secret_name = "prod_us_insights-snowflake-obfuscation"
          items = [{
            path    = "insights-snowflake-obfuscation.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-snowflake-obfuscation"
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
      environment = "prod-us",
      purpose     = "insights-snowflake-obfuscation",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-snowflake-obfuscation@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}

secret_manager = {
  insights-snowflake-obfuscation = {
    id = "prod_us_insights-snowflake-obfuscation"
    labels = {
      environment = "prod-us"
    }
  }
}
