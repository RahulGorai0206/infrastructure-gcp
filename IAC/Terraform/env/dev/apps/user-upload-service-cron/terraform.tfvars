service_project_id = "rbn-development"

# Artifact Registry
repo = {
  dev-us-east4-user-upload-service-cron-gar = {
    repo_name   = "dev-us-east4-user-upload-service-cron-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "user-upload-service-cron",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-user-upload-service-cron-us-east4" = {
    name                          = "dev-user-upload-service-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "user-upload-service-cron"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-service-cron-gar/user-upload-service-cron:cronjob-main-77a1e45"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_aws_user-upload-service"
        secret = {
          secret_name = "staging_aws_user-upload-service"
          items = [{
            path    = "staging_aws_user-upload-service.json"
            version = "1"
          }]
        }
      },
      {
        name = "staging-user-upload-service-cron-job"
        secret = {
          secret_name = "staging-user-upload-service-cron-job"
          items = [{
            path    = "staging-user-upload-service-cron-job.json"
            version = "2"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_user-upload-service"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging-user-upload-service-cron-job"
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
      purpose     = "user-upload-service-cronjob",
      region      = "us-east4"
    }
    launch_stage      = "GA"
    startup_cpu_boost = true
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "user-upload-service@rbn-development.iam.gserviceaccount.com"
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


scheduler_jobs = {
  "dev-user-upload-service-cron-us-east4" = {
    name                  = "dev-user-upload-service-us-east4-scheduler-job"
    region                = "us-east4"
    target_service_name   = "dev-user-upload-service-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 5 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}
