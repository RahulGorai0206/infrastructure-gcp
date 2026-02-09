/******************************************
  Details of Artifact Repository
*****************************************/

service_project_id = "rahul-production-us"


/******************************************
  Pub/Sub Configuration
*******************************************/

pubsub_config = {
  "event-audit-log-production-topic" = {
    service_project_id = "rahul-production-us"
    topic_name         = "event-audit-log-production-topic"
    create_topic       = false
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "event-audit-log-consumer-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "event-audit-log-consumer-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "event-audit-log-consumer-production-dlq" = {
    topic_name = "event-audit-log-consumer-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "event-audit-log-consumer-production-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Service Account Configuration
*******************************************/

service_account_configs = {
  event-audit-log-consumer = {
    service_account_name = "event-audit-log-consumer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_event-audit-log-consumer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_event-audit-log-consumer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "event-audit-log-consumer-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Cloud Run Configuration
*******************************************/

cloud_run = {
  "event-audit-log-consumer" = {
    service_name                  = "prod-us-event-audit-log-consumer-us-east4-cr"
    datadog_service_name          = "event-audit-log-consumer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "event-audit-log-consumer@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "event-audit-log-consumer"
    }
    volumes = [
      {
        name = "prod_aws_event-audit-log-consumer"
        secret = {
          secret = "prod_aws_event-audit-log-consumer"
          items = {
            path    = "prod_aws_event-audit-log-consumer.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_event-audit-log-consumer"
        secret = {
          secret = "prod_us_event-audit-log-consumer"
          items = {
            path    = "prod_us_event-audit-log-consumer.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-event-audit-log-consumer-gar/event-audit-log-consumer:production"
        container_name  = "event-audit-log-consumer"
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
            name       = "prod_aws_event-audit-log-consumer"
            mount_path = "/etc/env-secrets.d/10_secrets"
          },
          {
            name       = "prod_us_event-audit-log-consumer"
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
        liveness_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 3
    }
  }
}
