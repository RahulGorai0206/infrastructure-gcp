/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-retention-policy-enforcer-export-history-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "proxysql",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  retention-policy-enforcer-export-history = {
    service_account_name = "retention-policy-history"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-staging",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-retention-policy-enforcer-export-history-us-east4" = {
    name                          = "dev-retention-policy-enforcer-export-history-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "retention-policy-enforcer-export-history"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-retention-policy-enforcer-export-history-gar/retention-policy-enforcer-export-history:1.0.2"
    cloud_run_deletion_protection = true
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-staging"
        secret = {
          secret_name = "staging_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-staging" # The name of the secret in Secret Manager
          items = [
            {
              path    = "staging_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-staging.json"
              version = "11"
            }
          ]
        }
      }
    ]

    volume_mounts = [
      {
        name       = "staging_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-staging"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]

    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]

    exec = true
    labels = {
      environment = "dev",
      region      = "us-east4"
    }

    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "retention-policy-history@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-us-east4-retention-policy-enforcer-export-history" = {
    name                  = "dev-retention-policy-enforcer-export-history-us-east4-scheduler-job"
    region                = "us-east4"
    target_service_name   = "dev-retention-policy-enforcer-export-history-us-east4-cr-job"
    description           = "Triggers the invoice processing service every minute"
    schedule              = "*/30 * * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}
