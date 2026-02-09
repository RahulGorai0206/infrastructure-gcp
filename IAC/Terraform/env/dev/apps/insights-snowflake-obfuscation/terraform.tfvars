service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "insights-snowflake-obfuscation"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "insights-snowflake-obfuscation",
      region      = "us-east4"
    }
  }
}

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
    secret_name = "insights-snowflake-obfuscation",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-insights-snowflake-obfuscation-us-east4" = {
    name                          = "insights-snowflake-obfuscation-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "insights-snowflake-obfuscation"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-snowflake-obfuscation/insights-snowflake-obfuscation:staging"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "insights-snowflake-obfuscation"
        secret = {
          secret_name = "insights-snowflake-obfuscation"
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
      environment = "dev",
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
    service_account_email = "insights-snowflake-obfuscation@rbn-development.iam.gserviceaccount.com"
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

secret_manager = {
  insights-snowflake-obfuscation = {
    id = "insights-snowflake-obfuscation"
    labels = {
      environment = "dev"
    }
  }
}
