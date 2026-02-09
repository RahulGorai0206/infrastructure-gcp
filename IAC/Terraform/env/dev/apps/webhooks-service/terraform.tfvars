service_project_id = "rbn-development"


pubsub_config = {
  "webhooks-staging-internal-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "webhooks-staging-internal-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "webhooks-staging-internal-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "webhooks-staging-internal-queue-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "webhooks-staging-internal-queue-dlq" = {
    topic_name = "webhooks-staging-internal-queue-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "webhooks-staging-internal-queue-dlq-subscription"
      }
    ]
  }
  "webhooks-staging-data-pipeline-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "webhooks-staging-data-pipeline-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "webhooks-staging-data-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "webhooks-staging-data-pipeline-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "webhooks-staging-data-pipeline-dlq" = {
    topic_name = "webhooks-staging-data-pipeline-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "webhooks-staging-data-pipeline-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  webhooks-service = {
    repo_name   = "dev-us-east4-webhooks-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "webhooks-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  webhooks-service = {
    service_account_name = "webhooks-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_webhooks-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_webhooks-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_webhooks-service_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "webhooks-staging-internal-queue"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "webhooks-staging-data-pipeline-queue"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "webhooks-staging-internal-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "webhooks-service" = {
    service_name                  = "dev-webhooks-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "webhooks-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "webhooks-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "webhooks-service"
    }
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_webhooks-service"
        secret = {
          secret = "staging_aws_webhooks-service"
          items = {
            path    = "staging_aws_webhooks-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_webhooks-service"
        secret = {
          secret = "staging_webhooks-service"
          items = {
            path    = "staging_webhooks-service.json"
            version = "14"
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
        name = "staging_webhooks-service_mysql-ro"
        secret = {
          secret = "staging_webhooks-service_mysql-ro"
          items = {
            path    = "staging_webhooks-service_mysql-ro.json"
            version = "6"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-webhooks-service-gar/webhooks-service:1.6.2"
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
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "staging_aws_webhooks-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_webhooks-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_webhooks-service_mysql-ro"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Secret Manager configurations
# ------------------------------------------------------------------

secret_manager = {
  staging_webhooks-service_rahul-hooks-db-host = {
    id = "staging_webhooks-service_rahul-hooks-db-host"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-db-name = {
    id = "staging_webhooks-service_rahul-hooks-db-name"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-db-password = {
    id = "staging_webhooks-service_rahul-hooks-db-password"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-db-port = {
    id = "staging_webhooks-service_rahul-hooks-db-port"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-kafka-host = {
    id = "staging_webhooks-service_rahul-hooks-kafka-host"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-kafka-port = {
    id = "staging_webhooks-service_rahul-hooks-kafka-port"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-redis-host = {
    id = "staging_webhooks-service_rahul-hooks-redis-host"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-redis-port = {
    id = "staging_webhooks-service_rahul-hooks-redis-port"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_rahul-hooks-db-user = {
    id = "staging_webhooks-service_rahul-hooks-db-user"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_gcp-action-subscription = {
    id = "staging_webhooks-service_gcp-action-subscription"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_gcp-internal-subscription = {
    id = "staging_webhooks-service_gcp-internal-subscription"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_webhooks-service_gcp-internal-topic = {
    id = "staging_webhooks-service_gcp-internal-topic"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}
