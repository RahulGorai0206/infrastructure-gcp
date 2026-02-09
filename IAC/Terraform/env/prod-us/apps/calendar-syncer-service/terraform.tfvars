service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  calendar-syncer-service = {
    service_account_name = "calendar-syncer-service"
    project_level_roles  = ["roles/pubsub.viewer"]
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_calendar-syncer-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_calendar-syncer-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "rahul_sync_calendar_queue_topic_production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "rahul-sync-calendar-queue-topic-production-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "rahul-sync-calendar-queue-production"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "rahul-sync-calendar-queue-topic-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "rahul_sync_calendar_queue_topic_production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "rahul_sync_calendar_queue_topic_production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-sync-calendar-queue-production"
        ack_deadline_seconds         = 15
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-sync-calendar-queue-topic-production-dlq"
        max_delivery_attempts        = 5
        maximum_backoff              = "600s"
        minimum_backoff              = "20s"
      }
    ]
  },
  "rahul-sync-calendar-queue-topic-production-dlq" = {
    topic_name = "rahul-sync-calendar-queue-topic-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul-sync-calendar-queue-topic-production-dlq-subscription"
      }
    ]
  },
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "calendar-syncer-service" = {
    service_name                  = "calendar-syncer-service"
    datadog_service_name          = "calendar-syncer-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "calendar-syncer-service@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "calendar-syncer-service"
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
        name = "prod_aws_calendar-syncer-service"
        secret = {
          secret = "prod_aws_calendar-syncer-service"
          items = {
            path    = "prod_aws_calendar-syncer-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_calendar-syncer-service"
        secret = {
          secret = "prod_us_calendar-syncer-service"
          items = {
            path    = "prod_us_calendar-syncer-service.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-calendar-syncer-service-gar/calendar-syncer-service:production"
        container_name  = "calendar-syncer-service"
        ports = {
          container_port = 8080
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
            name       = "prod_aws_calendar-syncer-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_calendar-syncer-service"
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
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 10
    }

  }
}
