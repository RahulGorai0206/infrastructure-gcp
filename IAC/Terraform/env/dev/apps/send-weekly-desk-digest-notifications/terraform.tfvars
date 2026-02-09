service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "send-weekly-desk-digest-notifications"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "send-weekly-desk-digest-notifications",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  send-weekly-desk-digest-notifications = {
    service_account_name = "send-weekly-desk-digest-noti"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_automatic-desk-booking-service_cron_weekly-desk-digest-notification-job",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_aws_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-digest-email-notification-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "eventarc-us-east4-weekly-desk-digest-email-notifications-cf-stg-trigger-01-sub-656"
      role              = "roles/pubsub.subscriber"
    }
  }
}


# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-send-weekly-desk-digest-notifications-us-east4" = {
    name                          = "dev-send-weekly-desk-digest-notifications-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "send-weekly-desk-digest-notifications"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/send-weekly-desk-digest-notifications/send-weekly-desk-digest-notifications:main-7b62b37-20251028T123717Z"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "aws-secrets"
        secret = {
          secret_name = "staging_aws_automatic-desk-booking-service"
          items = [
            {
              path    = "staging_aws_automatic-desk-booking-service.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "secrets-volume-1"
        secret = {
          secret_name = "staging_automatic-desk-booking-service"
          items = [
            {
              path    = "staging_automatic-desk-booking-service.json"
              version = "26"
            }
          ]
        }
      },
      {
        name = "secrets-volume-2"
        secret = {
          secret_name = "staging_automatic-desk-booking-service_cron_weekly-desk-digest-notification-job"
          items = [
            {
              path    = "staging_automatic-desk-booking-service_cron_weekly-desk-digest-notification-job.json"
              version = "9"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "secrets-volume-1"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "secrets-volume-2"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "aws-secrets"
        mount_path = "/etc/env-secrets.d/10_secrets"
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
      purpose     = "send-weekly-desk-digest-notifications",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "send-weekly-desk-digest-noti@rbn-development.iam.gserviceaccount.com"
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
  "dev-send-weekly-desk-digest-notifications-us-east4" = {
    name                  = "dev-send-weekly-desk-digest-notifications-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-send-weekly-desk-digest-notifications-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "15 * * * 4"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}
