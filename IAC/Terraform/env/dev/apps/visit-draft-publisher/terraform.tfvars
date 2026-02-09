service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-visit-draft-publisher-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "visit-draft-publisher",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  visit-draft-publisher = {
    service_account_name = "visit-draft-publisher"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "visit-draft-publisher-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "visit-draft-publisher-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_visit-draft-publisher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_visit-draft-publisher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

secret_manager = {
  staging-visit-draft-publisher = {
    id = "staging-visit-draft-publisher"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "visit-draft-publisher-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "visit-draft-publisher-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "visit-draft-publisher-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-draft-publisher-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "visit-draft-publisher-staging-dlq" = {
    topic_name = "visit-draft-publisher-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-draft-publisher-staging-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

cloud_run = {
  "visit-draft-publisher" = {
    service_name                  = "dev-visit-draft-publisher-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "visit-draft-publisher"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "visit-draft-publisher@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "visit-draft-publisher"
    }
    volumes = [
      {
        name = "staging_aws_visit-draft-publisher"
        secret = {
          secret = "staging_aws_visit-draft-publisher"
          items = {
            path    = "staging_aws_visit-draft-publisher.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_visit-draft-publisher"
        secret = {
          secret = "staging_visit-draft-publisher"
          items = {
            path    = "staging_visit-draft-publisher.json"
            version = "10"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-visit-draft-publisher-gar/visit-draft-publisher:staging-1"
        container_name  = "visit-draft-publisher"
        ports = {
          container_port = 4022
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
            name       = "staging_aws_visit-draft-publisher"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_visit-draft-publisher"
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
            port         = 4022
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
            port         = 4022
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
