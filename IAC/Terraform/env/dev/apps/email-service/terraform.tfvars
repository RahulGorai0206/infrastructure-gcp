/******************************************
  Details of email-service Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-email-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "email-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  email-service = {
    service_account_name = "email-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_email-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_email-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "rahul_email_queue_staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "rahul-email-pubsub-topic-staging-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "rahul-email-pubsub-subscription-staging"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "rahul-email-pubsub-topic-staging-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-03" = {
      subscription_name = "pending-exports-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


cloud_run = {
  "email-service" = {
    service_name                  = "dev-email-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "email-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "email-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "email-service"
    }
    volumes = [
      {
        name = "staging_aws_email-service"
        secret = {
          secret = "staging_aws_email-service"
          items = {
            path    = "staging_aws_email-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_email-service"
        secret = {
          secret = "staging_email-service"
          items = {
            path    = "staging_email-service.json"
            version = "11"
          }
        }
      }
    ]
    containers = [
      {
        container_image   = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-email-service-gar/rahul-email-service:staging13"
        container_name    = "email-service"
        container_command = []
        container_args    = ["/usr/local/bin/rahul-email-service"]
        ports = {
          container_port = 4114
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
            name       = "staging_aws_email-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_email-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/health"
            port         = 4114
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/health"
            port         = 4114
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


# host_project_id   = "rahul-management"
# region       = "us-east4"
# certificate_name = "dev-email-service-int-cert"
# domain_names = ["email-service.rahuldev.co"]

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "rahul_email_queue_staging" = {
    service_project_id = "rbn-development"
    topic_name         = "rahul_email_queue_staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-email-pubsub-subscription-staging"
        ack_deadline_seconds         = 20
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-email-pubsub-topic-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "rahul-email-pubsub-topic-staging-dlq" = {
    topic_name = "rahul-email-pubsub-topic-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul-email-pubsub-topic-staging-dlq-subscription"
      }
    ]
  }
}
