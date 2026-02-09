service_project_id = "rahul-production-us"


pubsub_config = {
  "webhooks-production-internal-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "webhooks-production-internal-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "webhooks-production-internal-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "webhooks-production-internal-queue-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "webhooks-production-internal-queue-dlq" = {
    topic_name = "webhooks-production-internal-queue-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "webhooks-production-internal-queue-dlq-subscription"
      }
    ]
  }
  "webhooks-production-data-pipeline-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "webhooks-production-data-pipeline-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "webhooks-production-data-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "webhooks-production-data-pipeline-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "webhooks-production-data-pipeline-dlq" = {
    topic_name = "webhooks-production-data-pipeline-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "webhooks-production-data-pipeline-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------


service_account_configs = {
  webhooks-service = {
    service_account_name = "webhooks-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_webhooks-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_webhooks-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_webhooks-service_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "webhooks-production-internal-queue"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "webhooks-production-data-pipeline-queue"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "webhooks-production-internal-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "webhooks-service" = {
    service_name                  = "prod-us-webhooks-service-us-east4-cr"
    datadog_service_name          = "webhooks-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "webhooks-service@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "webhooks-service"
    }
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_webhooks-service"
        secret = {
          secret = "prod_aws_webhooks-service"
          items = {
            path    = "prod_aws_webhooks-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_webhooks-service"
        secret = {
          secret = "prod_us_webhooks-service"
          items = {
            path    = "prod_us_webhooks-service.json"
            version = "latest"
          }
          liveness_probe = {
            initial_delay_seconds = 10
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
      },
      {
        name = "prod_us_webhooks-service_mysql-ro"
        secret = {
          secret = "prod_us_webhooks-service_mysql-ro"
          items = {
            path    = "prod_us_webhooks-service_mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-webhooks-service-gar/webhooks-service:production"
        container_name  = "webhooks-service"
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
            memory = "2Gi"
          }
        }

        volume_mounts = [
          {
            name       = "prod_aws_webhooks-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_webhooks-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_webhooks-service_mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          tcp_socket = {
            port = 8080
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

# ------------------------------------------------------------------
# Secret Manager configurations
# ------------------------------------------------------------------

secret_manager = {
  prod_us_webhooks-service_mysql-ro = {
    id = "prod_us_webhooks-service_mysql-ro"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-db-host = {
    id = "prod_us_webhooks-service_rahul-hooks-db-host"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-db-name = {
    id = "prod_us_webhooks-service_rahul-hooks-db-name"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-db-password = {
    id = "prod_us_webhooks-service_rahul-hooks-db-password"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-db-port = {
    id = "prod_us_webhooks-service_rahul-hooks-db-port"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-kafka-host = {
    id = "prod_us_webhooks-service_rahul-hooks-kafka-host"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-kafka-port = {
    id = "prod_us_webhooks-service_rahul-hooks-kafka-port"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-redis-host = {
    id = "prod_us_webhooks-service_rahul-hooks-redis-host"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-redis-port = {
    id = "prod_us_webhooks-service_rahul-hooks-redis-port"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_rahul-hooks-db-user = {
    id = "prod_us_webhooks-service_rahul-hooks-db-user"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_gcp-action-subscription = {
    id = "prod_us_webhooks-service_gcp-action-subscription"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_gcp-internal-subscription = {
    id = "prod_us_webhooks-service_gcp-internal-subscription"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_webhooks-service_gcp-internal-topic = {
    id = "prod_us_webhooks-service_gcp-internal-topic"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}
