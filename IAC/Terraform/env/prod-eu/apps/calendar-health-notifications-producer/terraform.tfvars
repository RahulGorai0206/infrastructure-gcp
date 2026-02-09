service_project_id = "rahul-production-eu"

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
    secret_name = "prod_eu_calendar-health-notifications-producer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_03" = {
    secret_name = "prod_aws_calendar-health-notifications-producer",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "unhealthy-calendars-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "calendar-health-notifications-producer" = {
    name                          = "calendar-health-notifications-producer"
    datadog_service_name          = "calendar-health-notifications-producer"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-calendar-health-notifications-producer-gar/calendar-health-notifications-producer:production"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_aws_calendar-health-notifications-producer"
        secret = {
          secret_name = "prod_aws_calendar-health-notifications-producer"
          items = [
            {
              path    = "prod_aws_calendar-health-notifications-producer.json"
              version = "4"
            }
          ]
        }
      },
      {
        name = "prod_eu_calendar-health-notifications-producer"
        secret = {
          secret_name = "prod_eu_calendar-health-notifications-producer"
          items = [
            {
              path    = "prod_eu_calendar-health-notifications-producer.json"
              version = "4"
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
        name       = "prod_eu_calendar-health-notifications-producer"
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
      environment = "prod-eu",
      purpose     = "calendar-health-notifications-producer",
      region      = "eu-west3"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "calendar-health-notif-prod@rahul-production-eu.iam.gserviceaccount.com"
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

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "prod-eu-calendar-health-notifications-producer-scheduler" = {
    name                  = "prod-eu-calendar-health-notifications-producer-scheduler"
    region                = "europe-west3"
    target_service_name   = "calendar-health-notifications-producer"
    description           = "Scheduler for Calendar Health Notifications Producer"
    schedule              = "0 */3 * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "unhealthy-calendars-production-queue" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "unhealthy-calendars-production-queue"
    topic_labels = {
      env    = "prod-eu",
      region = "eu-west3"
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
      env    = "prod-eu",
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "unhealthy-calendars-production-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}


