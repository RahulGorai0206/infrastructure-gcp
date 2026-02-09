service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  badge-presence-collector-worker = {
    service_account_name = "badge-pre-collector-worker-sa"
    project_level_roles  = ["roles/logging.logWriter", "roles/pubsub.viewer"]
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_aws_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "visit-events-production" = {
    topic_name          = "visit-events-production"
    create_topic        = false
    grant_token_creator = false
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "visit-to-badge-presence-collector-worker-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
      {
        name                         = "badge-presence-collector-visits-subscription-production"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "visit-events-production-dlq" = {
    topic_name          = "visit-events-production-dlq"
    create_topic        = false
    grant_token_creator = false
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-to-badge-presence-collector-worker-production-dlq-subscription"
      }
    ]
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-listener-01" = {
      topic_name = "visit-events-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-listener-02" = {
      topic_name = "visit-events-production-dlq"
      role       = "roles/pubsub.publisher"
    },
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "visit-to-badge-presence-collector-worker-production-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-01-viewer" = {
      subscription_name = "visit-to-badge-presence-collector-worker-production-subscription"
      role              = "roles/pubsub.viewer"
    },
    "sub-listener-02" = {
      subscription_name = "visit-to-badge-presence-collector-worker-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-03" = {
      subscription_name = "badge-presence-collector-visits-subscription-production"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "badge-presence-collector-worker" = {
    service_name                  = "badge-presence-collector-worker"
    datadog_service_name          = "badge-presence-collector-worker"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "badge-pre-collector-worker-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "badge-presence-collector-worker"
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
        name = "prod_aws_badge-presence-collector-worker"
        secret = {
          secret = "prod_aws_badge-presence-collector-worker",
          items = {
            path    = "prod_aws_badge-presence-collector-worker.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_badge-presence-collector-worker"
        secret = {
          secret = "prod_us_badge-presence-collector-worker",
          items = {
            path    = "prod_us_badge-presence-collector-worker.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_badge-presence-collector-web"
        secret = {
          secret = "prod_us_badge-presence-collector-web",
          items = {
            path    = "prod_us_badge-presence-collector-web.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_aws_badge-presence-collector-web"
        secret = {
          secret = "prod_aws_badge-presence-collector-web"
          items = {
            path    = "prod_aws_badge-presence-collector-web.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-worker-gar/badge-presence-collector-worker:production"
        container_name  = "rahul-badge-presence-collector-worker"
        ports = {
          container_port = 4000
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_badge-presence-collector-web"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_aws_badge-presence-collector-worker"
            mount_path = "/etc/env-secrets.d/02_secrets"
          },
          {
            name       = "prod_us_badge-presence-collector-web"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_badge-presence-collector-worker"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "2Gi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 4000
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
            port         = 4000
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"

    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }
  }
}
