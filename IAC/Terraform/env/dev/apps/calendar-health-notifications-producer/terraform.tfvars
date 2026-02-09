service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------
# Note: Pub/Sub topics and subscriptions already exist in GCP, managed outside of Terraform
# The producer publishes to: unhealthy-calendars-staging
# Consumer reads from: unhealthy-calendars-staging-pull-sub
# Dead letter topic: unhealthy-calendars-staging-dlq

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-calendar-health-notifications-producer-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "Docker Images for Calendar Health Notifications Producer"
    labels = {
      environment = "dev",
      purpose     = "calendar-health-notifications-producer",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  calendar-health-notifications-producer = {
    service_account_name = "calendar-health-notif-prod"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_calendar-health-notifications-producer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "unhealthy-calendars-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-calendar-health-notifications-producer-us-east4" = {
    name                          = "dev-calendar-health-notifications-producer-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "calendar-health-notifications-producer"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-calendar-health-notifications-producer-gar/calendar-health-notifications-producer:staging"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_calendar-health-notifications-producer"
        secret = {
          secret_name = "staging_calendar-health-notifications-producer"
          items = [
            {
              path    = "staging_calendar-health-notifications-producer.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_calendar-health-notifications-producer"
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
      purpose     = "calendar-health-notifications-producer",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "calendar-health-notif-prod@rbn-development.iam.gserviceaccount.com"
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

scheduler_jobs = {
  "dev-calendar-health-notifications-producer-scheduler" = {
    name                  = "dev-calendar-health-notifications-producer-scheduler"
    region                = "us-east4"
    target_service_name   = "dev-calendar-health-notifications-producer-us-east4-cr-job"
    description           = "Scheduler for Calendar Health Notifications Producer"
    schedule              = "0 */3 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ----------------------------------------------------
# Secret Manager ---
# ----------------------------------------------------
# Note: Secret already exists in GCP, managed outside of Terraform
