/******************************************
  Project Configuration
*******************************************/

service_project_id = "rahul-production-eu"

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
  prod_datadog_base = {
    secret_name         = "prod_datadog_base",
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
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/cdc-monitoring:prod-eu"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "europe-west3"
      },
      {
        name  = "ENVIRONMENT"
        value = "production"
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
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    exec = true
    labels = {
      environment = "prod-eu"
      region      = "europe-west3"
      purpose     = "cdc-monitoring"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "cdc-monitoring@rahul-production-eu.iam.gserviceaccount.com"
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
    region                = "europe-west3"
    target_service_name   = "cdc_monitoring"
    description           = "Scheduler for CDC Monitoring - runs every 10 minutes"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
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
      environment = "prod-eu"
    }
  }
}

