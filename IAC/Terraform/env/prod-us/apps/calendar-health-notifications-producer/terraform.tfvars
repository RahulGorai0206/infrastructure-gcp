service_project_id = "rahul-production-us"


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
    secret_name = "prod_us_calendar-health-notifications-producer"
    role        = "roles/pubsub.subscriber"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "calendar-health-notifications-producer" = {
    name                          = "calendar-health-notifications-producer"
    datadog_service_name          = "calendar-health-notifications-producer"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-calendar-health-notifications-producer-gar/calendar-health-notifications-producer:production"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_calendar-health-notifications-producer"
        secret = {
          secret_name = "prod_aws_calendar-health-notifications-producer"
          items = [
            {
              path    = "prod_aws_calendar-health-notifications-producer.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "prod_us_calendar-health-notifications-producer"
        secret = {
          secret_name = "prod_us_calendar-health-notifications-producer"
          items = [
            {
              path    = "prod_us_calendar-health-notifications-producer.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_calendar-health-notifications-producer"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_calendar-health-notifications-producer"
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
      environment = "prod-us",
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
    service_account_email = "calendar-health-notif-prod@rahul-production-us.iam.gserviceaccount.com"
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

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "prod-us-calendar-health-notifications-producer-scheduler" = {
    name                  = "prod-us-calendar-health-notifications-producer-scheduler"
    region                = "us-east4"
    target_service_name   = "calendar-health-notifications-producer"
    description           = "Scheduler for Calendar Health Notifications Producer"
    schedule              = "0 */3 * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "unhealthy-calendars-production-queue" = {
    topic_name = "unhealthy-calendars-production-queue"
    topic_labels = {
      env    = "prod-us",
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "unhealthy-calendars-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "unhealthy-calendars-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "unhealthy-calendars-production-dlq" = {
    topic_name = "unhealthy-calendars-production-dlq"
    topic_labels = {
      env    = "prod-us",
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "unhealthy-calendars-production-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}
