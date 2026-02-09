service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  draft-event-listener = {
    service_account_name = "draft-event-listener-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_draft-event-listener",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_draft-event-listener-mysql-rw",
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
      topic_name = "draft-event-listener-prod-eu"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "draft-event-listener-prod-eu-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "draft-production"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "draft-event-listener-prod-eu-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "draft-event-listener-prod-eu" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "draft-event-listener-prod-eu"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "draft-production"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "draft-event-listener-prod-eu-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "draft-event-listener-prod-eu-dlq" = {
    topic_name = "draft-event-listener-prod-eu-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "draft-event-listener-prod-eu-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "draft-event-listener" = {
    service_name                  = "draft-event-listener"
    datadog_service_name          = "draft-event-listener"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "draft-event-listener-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-eu"
      purpose = "draft-event-listener"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_draft-event-listener"
        secret = {
          secret = "prod_aws_draft-event-listener"
          items = {
            path    = "prod_aws_draft-event-listener.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_draft-event-listener"
        secret = {
          secret = "prod_eu_draft-event-listener"
          items = {
            path    = "prod_eu_draft-event-listener.json"
            version = "10"
          }
        }
      },
      {
        name = "prod_eu_draft-event-listener-mysql-rw"
        secret = {
          secret = "prod_eu_draft-event-listener-mysql-rw"
          items = {
            path    = "prod_eu_draft-event-listener-mysql-rw.json"
            version = "3"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-draft-event-listener-gar/rahul-graphql-draft-event-listener:production"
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
            name       = "prod_eu_draft-event-listener"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_eu_draft-event-listener-mysql-rw"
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
      max_instance_count = 5
    }
  }
}
