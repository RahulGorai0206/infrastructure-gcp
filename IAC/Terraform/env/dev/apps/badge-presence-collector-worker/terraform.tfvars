# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id = "rbn-development"
# certificate_name = "dev-badge-presence-collector-worker-cert"
# domain_names = [
#   "badges.rahuldev.co",
# ]
# location                = "global"

repo = {
  dev-us-east4-badge-presence-collector-worker-gar = {
    repo_name   = "dev-us-east4-badge-presence-collector-worker-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "badge-presence-collector-worker",
      region      = "us-east4"
    }
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/
pubsub_config = {
  "visit-events-staging" = {
    service_project_id  = "rbn-development"
    topic_name          = "visit-events-staging"
    create_topic        = false
    grant_token_creator = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "visit-to-badge-presence-collector-worker-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "visit-events-staging-dlq" = {
    topic_name          = "visit-events-staging-dlq"
    create_topic        = false
    grant_token_creator = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-to-badge-presence-collector-worker-staging-dlq-subscription"
      }
    ]
  }
}

service_account_configs = {
  badge-presence-collector-worker = {
    service_account_name = "badge-pre-collector-worker"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "staging_aws_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-listener-01" = {
      topic_name = "visit-events-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-listener-02" = {
      topic_name = "visit-events-staging-dlq"
      role       = "roles/pubsub.publisher"
    },
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "visit-to-badge-presence-collector-worker-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-01-viewer" = {
      subscription_name = "visit-to-badge-presence-collector-worker-staging-subscription"
      role              = "roles/pubsub.viewer"
    },
    "sub-listener-02" = {
      subscription_name = "visit-to-badge-presence-collector-worker-staging-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
  }
}

cloud_run = {
  "badge-presence-collector-worker" = {
    service_name                  = "dev-badge-presence-collector-worker-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "badge-presence-collector-worker"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "badge-pre-collector-worker@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "badge-presence-collector-worker"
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
        name = "staging_aws_badge-presence-collector-worker"
        secret = {
          secret = "staging_aws_badge-presence-collector-worker"
          items = {
            path    = "staging_aws_badge-presence-collector-worker.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_badge-presence-collector-worker"
        secret = {
          secret = "staging_badge-presence-collector-worker"
          items = {
            path    = "staging_badge-presence-collector-worker.json"
            version = "9"
          }
        }
      },
      {
        name = "staging_badge-presence-collector-web"
        secret = {
          secret = "staging_badge-presence-collector-web"
          items = {
            path    = "staging_badge-presence-collector-web.json"
            version = "15"
          }
        }
      },
      {
        name = "staging_aws_badge-presence-collector-web"
        secret = {
          secret = "staging_aws_badge-presence-collector-web"
          items = {
            path    = "staging_aws_badge-presence-collector-web.json"
            version = "2"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-worker-gar/badge-presence-collector-worker:dev"
        container_name  = "rahul-badge-presence-collector-worker"
        ports = {
          container_port = 4000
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
            name       = "staging_aws_badge-presence-collector-web"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_aws_badge-presence-collector-worker"
            mount_path = "/etc/env-secrets.d/02_secrets"
          },
          {
            name       = "staging_badge-presence-collector-web"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_badge-presence-collector-worker"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 4
    }
  }
}
