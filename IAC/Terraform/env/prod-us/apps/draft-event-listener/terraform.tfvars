service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  draft-event-listener = {
    service_account_name = "draft-event-listener-sa"
  }
}

location = "global"

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_draft-event-listener-mysql-rw",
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
      topic_name = "draft-event-listener-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "draft-event-listener-production-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "draft-event-listener-production-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "draft-event-listener-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

# Pub/Sub resources are managed by federation-draft terraform config:
# - Topic: draft-event-listener-production
# - Subscription: draft-event-listener-production-subscription
# - DLQ Topic: draft-event-listener-production-dlq
# - DLQ Subscription: draft-event-listener-production-dlq-subscription
pubsub_config = {}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "draft-event-listener" = {
    service_name                  = "draft-event-listener"
    datadog_service_name          = "draft-event-listener"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "draft-event-listener-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "draft-event-listener"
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
        name = "prod_aws_draft-event-listener"
        secret = {
          secret = "prod_aws_draft-event-listener"
          items = {
            path    = "prod_aws_draft-event-listener.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_draft-event-listener"
        secret = {
          secret = "prod_us_draft-event-listener"
          items = {
            path    = "prod_us_draft-event-listener.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_draft-event-listener-mysql-rw"
        secret = {
          secret = "prod_us_draft-event-listener-mysql-rw"
          items = {
            path    = "prod_us_draft-event-listener-mysql-rw.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-draft-event-listener-gar/rahul-graphql-draft-event-listener/rahul-graphql-draft-event-listener:production"
        container_name  = "draft-event-listener"
        ports = {
          container_port = 4022
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_draft-event-listener"
            mount_path = "/etc/env-secrets.d/10_secrets"
          },
          {
            name       = "prod_us_draft-event-listener"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_draft-event-listener-mysql-rw"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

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
    max_instance_request_concurrency = "100"

    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}
