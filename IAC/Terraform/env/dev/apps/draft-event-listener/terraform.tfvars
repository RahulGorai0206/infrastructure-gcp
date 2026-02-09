/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-draft-event-listener-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "draft-event-listener",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  draft-event-listener = {
    service_account_name = "draft-event-listener"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_draft-event-listener_mysql-rw",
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
      topic_name = "draft-event-listener-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "draft-event-listener-staging-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "draft-event-listener-staging"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "draft-event-listener-staging-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}



# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "draft-event-listener-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "draft-event-listener-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "draft-event-listener-staging"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "draft-event-listener-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "draft-event-listener-staging-dlq" = {
    topic_name = "draft-event-listener-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "draft-event-listener-staging-dlq-subscription"
      }
    ]
  }
}

cloud_run = {
  "draft-event-listener" = {
    service_name                  = "dev-draft-event-listener-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "draft-event-listener"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "draft-event-listener@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "draft-event-listener"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_draft-event-listener"
        secret = {
          secret = "staging_aws_draft-event-listener"
          items = {
            path    = "staging_aws_draft-event-listener.json"
            version = "2"
          }
        }
      },
      {
        name = "staging_draft-event-listener"
        secret = {
          secret = "staging_draft-event-listener"
          items = {
            path    = "staging_draft-event-listener.json"
            version = "34"
          }
        }
      },
      {
        name = "staging_draft-event-listener_mysql-rw"
        secret = {
          secret = "staging_draft-event-listener_mysql-rw"
          items = {
            path    = "staging_draft-event-listener_mysql-rw.json"
            version = "5"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-draft-event-listener-gar/rahul-graphql-draft-event-listener:staging3"
        container_name  = "draft-event-listener"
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
            name       = "staging_aws_draft-event-listener"
            mount_path = "/etc/env-secrets.d/10_secrets"
          },
          {
            name       = "staging_draft-event-listener"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_draft-event-listener_mysql-rw"
            mount_path = "/etc/env-secrets.d/30_secrets"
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
