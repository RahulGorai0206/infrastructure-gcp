service_project_id = "rahul-production-us"

/******************************************
  Details of Artifact Repository
 *****************************************/


service_account_configs = {
  notifications-desk-checkin-reminders = {
    service_account_name = "notify-desk-checkin-reminders"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_notifications-desk-checkin-reminders",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_notifications-desk-checkin-reminders",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-checkin-reminders-intake-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "desk-checkin-reminders-intake-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "notifications-desk-checkin-reminders" = {
    service_name                  = "prod-us-notify-desk-checkin-reminders-us-east4-cr"
    datadog_service_name          = "notifications-desk-checkin-reminders"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notify-desk-checkin-reminders@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "notifications-desk-checkin-reminders"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_notifications-desk-checkin-reminders"
        secret = {
          secret = "prod_aws_notifications-desk-checkin-reminders"
          items = {
            path    = "prod_aws_notifications-desk-checkin-reminders.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_notifications-desk-checkin-reminders"
        secret = {
          secret = "prod_us_notifications-desk-checkin-reminders"
          items = {
            path    = "prod_us_notifications-desk-checkin-reminders.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notifications-desk-checkin-reminders/notifications-desk-checkin-reminders:production"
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
            name       = "prod_aws_notifications-desk-checkin-reminders"
            mount_path = "/etc/env-secrets.d/secrets1"
          },
          {
            name       = "prod_us_notifications-desk-checkin-reminders"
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}

pubsub_config = {
  "desk-checkin-reminders-intake-production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "desk-checkin-reminders-intake-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "desk-checkin-reminders-intake-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "desk-checkin-reminders-intake-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "notify-desk-checkin-reminders@rahul-production-us.iam.gserviceaccount.com"
      },
    ]
  },
  "desk-checkin-reminders-intake-production-dlq" = {
    topic_name = "desk-checkin-reminders-intake-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "desk-checkin-reminders-intake-production-dlq-subscription"
        service_account = "notify-desk-checkin-reminders@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  }
}
