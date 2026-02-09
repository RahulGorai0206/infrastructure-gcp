/******************************************
  Project Configuration
*******************************************/

service_project_id = "rbn-development"

/******************************************
  Service Account Configurations
*******************************************/

service_account_configs = {
  cdc_monitoring = {
    service_account_name = "cdc-monitoring"
  }
}

secret_iam_bindings = {
  cdc_monitoring = {
    secret_name         = "cdc-monitoring",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "cdc_monitoring"
  },
  staging_datadog_base = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "cdc_monitoring"
  },
}

/******************************************
  Cloud Run Job IAM Permissions
*******************************************/

cloud_run_job_iam_bindings = {
  "cdc_monitoring_can_view_itself" = {
    service_account_key = "cdc_monitoring",
    target_job_key      = "cdc_monitoring",
    role                = "roles/run.viewer"
  },
}


/******************************************
  Cloud Run Jobs Configuration
*******************************************/

cloud_run_jobs = {
  cdc_monitoring = {
    name                          = "cdc-monitoring"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/cdc-monitoring:staging"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "us-east4"
      },
      {
        name  = "ENVIRONMENT"
        value = "staging"
      },
    ]
    volumes = [
      {
        name = "cdc-monitoring"
        secret = {
          secret_name = "cdc-monitoring"
          items = [{
            path    = "cdc-monitoring.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "cdc-monitoring"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-gke-pvt-us-east4-subnet"
      }
    }
    exec = true
    labels = {
      environment = "dev"
      region      = "us-east4"
      purpose     = "cdc-monitoring"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "cdc-monitoring@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "43200s" # 12 hours
  }
}

/******************************************
  Cloud Scheduler Jobs Configuration
*******************************************/

scheduler_jobs = {
  cdc_monitoring_scheduler = {
    name                  = "cdc-monitoring-scheduler"
    region                = "us-east4"
    target_service_name   = "cdc_monitoring"
    description           = "Scheduler for CDC Monitoring - runs once a day at 7am"
    schedule              = "0 7 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
    attempt_deadline      = "60s"
    retry_count           = 3
    http_body             = "{}"
  }
}

/******************************************
  Secret Manager Configurations
*******************************************/

secret_manager = {
  cdc-monitoring = {
    id = "cdc-monitoring"
    labels = {
      environment = "dev"
    }
  }
}
