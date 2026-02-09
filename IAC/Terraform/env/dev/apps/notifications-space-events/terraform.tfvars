service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "notifications-space-events"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "notifications-space-events",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  notifications-space-events = {
    service_account_name = "notifications-space-events"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_notifications-space-events",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_notifications-space-events",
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
      topic_name = "notifications-space-events-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "notifications-space-events-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "notifications-space-events" = {
    service_name                  = "dev-notifications-space-events-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "notifications-space-events"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notifications-space-events@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "notifications-space-events"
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
        name = "staging_aws_notifications-space-events"
        secret = {
          secret = "staging_aws_notifications-space-events"
          items = {
            path    = "staging_aws_notifications-space-events.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_notifications-space-events"
        secret = {
          secret = "staging_notifications-space-events"
          items = {
            path    = "staging_notifications-space-events.json"
            version = "13"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notifications-space-events/notifications-space-events:staging"
        container_name  = "notifications-space-events"
        container_args  = ["npm", "--workspace", "notifications-space-events", "start"]
        ports = {
          container_port = 54421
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
            name       = "staging_aws_notifications-space-events"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_notifications-space-events"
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
            port         = 54421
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
            port         = 54421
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
  "notifications-space-events-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "notifications-space-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "notifications-space-events-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "notifications-space-events-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "notifications-space-events@rbn-development.iam.gserviceaccount.com"
      }
    ]
  },
  "notifications-space-events-staging-dlq" = {
    topic_name = "notifications-space-events-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "notifications-space-events-staging-dlq-subscription"
        service_account = "notifications-space-events@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
}
