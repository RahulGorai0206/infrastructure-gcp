
service_project_id = "rahul-production-eu"

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "user-upload-service-job" = {
    name                          = "user-upload-service-job"
    datadog_service_name          = "user-upload-service-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-service-cron-gar/user-upload-service-cron:production"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_aws_user-upload-service"
        secret = {
          secret_name = "prod_aws_user-upload-service"
          items = [{
            path    = "prod_aws_user-upload-service.json"
            version = "3"
          }]
        }
      },
      {
        name = "prod_eu_user-upload-service-cron"
        secret = {
          secret_name = "prod_eu_user-upload-service-cron"
          items = [{
            path    = "prod_eu_user-upload-service-cron.json"
            version = "2"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_user-upload-service"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_eu_user-upload-service-cron"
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
      environment = "prod-eu",
      purpose     = "user-upload-service-cron-job",
      region      = "eu-west3"
    }
    cpu_idle          = false
    startup_cpu_boost = true
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "user-upload-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
  }
}


scheduler_jobs = {
  "user-upload-service-job" = {
    name                  = "user-upload-service-scheduler"
    region                = "europe-west3"
    target_service_name   = "user-upload-service-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 3 * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

