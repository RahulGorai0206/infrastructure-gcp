service_project_id = "rahul-production-us"

/******************************************
  Details of Artifact Repository
 *****************************************/



service_account_configs = {
  notifications-space-events = {
    service_account_name = "notifications-space-events"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_notifications-space-events",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_notifications-space-events",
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
      topic_name = "notifications-space-events-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "notifications-space-events-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "notifications-space-events" = {
    service_name                  = "prod-us-notifications-space-events-us-east4-cr"
    datadog_service_name          = "notifications-space-events"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notifications-space-events@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "notifications-space-events"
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
        name = "prod_aws_notifications-space-events"
        secret = {
          secret = "prod_aws_notifications-space-events"
          items = {
            path    = "prod_aws_notifications-space-events.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_notifications-space-events"
        secret = {
          secret = "prod_us_notifications-space-events"
          items = {
            path    = "prod_us_notifications-space-events.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notifications-space-events/notifications-space-events:production"
        container_name  = "notifications-space-events"
        container_args  = ["npm", "--workspace", "notifications-space-events", "start"]
        ports = {
          container_port = 54423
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
            name       = "prod_aws_notifications-space-events"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_notifications-space-events"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 54423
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
            port         = 54423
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
  "notifications-space-events-production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "notifications-space-events-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "notifications-space-events-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "notifications-space-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "notifications-space-events@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  },
  "notifications-space-events-production-dlq" = {
    topic_name = "notifications-space-events-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "notifications-space-events-production-dlq-subscription"
        service_account = "notifications-space-events@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  }
}
