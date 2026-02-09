service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "notifications-desk-checkin-reminders"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "notifications-desk-checkin-reminders",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  notifications-desk-checkin-reminders = {
    service_account_name = "notify-desk-checkin-reminders"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_notifications-desk-checkin-reminders",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_notifications-desk-checkin-reminders",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-checkin-reminders-intake-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "desk-checkin-reminders-intake-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "notifications-desk-checkin-reminders" = {
    service_name                  = "dev-notify-desk-checkin-reminders-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "notifications-desk-checkin-reminders"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notify-desk-checkin-reminders@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "notifications-desk-checkin-reminders"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_notifications-desk-checkin-reminders"
        secret = {
          secret = "staging_aws_notifications-desk-checkin-reminders"
          items = {
            path    = "staging_aws_notifications-desk-checkin-reminders.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_notifications-desk-checkin-reminders"
        secret = {
          secret = "staging_notifications-desk-checkin-reminders"
          items = {
            path    = "staging_notifications-desk-checkin-reminders.json"
            version = "18"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notifications-desk-checkin-reminders/notifications-desk-checkin-reminders:staging"
        container_name  = "notifications-desk-checkin-reminders"
        container_args  = ["npm", "--workspace", "notifications-desk-checkin-reminders", "start"]
        ports = {
          container_port = 54420
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "staging_aws_notifications-desk-checkin-reminders"
            mount_path = "/etc/env-secrets.d/secrets1"
          },
          {
            name       = "staging_notifications-desk-checkin-reminders"
            mount_path = "/etc/env-secrets.d/secrets2"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 54420
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 54420
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

pubsub_config = {
  "desk-checkin-reminders-intake-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "desk-checkin-reminders-intake-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "desk-checkin-reminders-intake-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "desk-checkin-reminders-intake-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "notify-desk-checkin-reminders@rbn-development.iam.gserviceaccount.com"
      },
    ]
  },
  "desk-checkin-reminders-intake-staging-dlq" = {
    topic_name = "desk-checkin-reminders-intake-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "desk-checkin-reminders-intake-staging-dlq-subscription"
        service_account = "notify-desk-checkin-reminders@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
}
