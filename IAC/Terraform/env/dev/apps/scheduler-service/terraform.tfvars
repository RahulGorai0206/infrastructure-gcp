host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-scheduler-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "scheduler-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  scheduler-service = {
    service_account_name = "scheduler-service"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-checkin-reminders-intake-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "notifications-space-events-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "scheduler-staging-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "subscription-subscriber-01" = {
      subscription_name = "scheduler-staging-data-pipeline-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_scheduler-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_scheduler-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_scheduler-service_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/


cloud_run = {
  "scheduler-service" = {
    service_name                  = "dev-scheduler-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "scheduler-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "scheduler-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "scheduler-service"
    }
    volumes = [
      {
        name = "staging_aws_scheduler-service"
        secret = {
          secret = "staging_aws_scheduler-service"
          items = {
            path    = "staging_aws_scheduler-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_scheduler-service"
        secret = {
          secret = "staging_scheduler-service"
          items = {
            path    = "staging_scheduler-service.json"
            version = "36"
          }
        }
      },
      {
        name = "staging_scheduler-service_mysql-ro"
        secret = {
          secret = "staging_scheduler-service_mysql-ro"
          items = {
            path    = "staging_scheduler-service_mysql-ro.json"
            version = "6"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-scheduler-service-gar/scheduler-service:dev"
        container_name  = "scheduler-service"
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
            memory = "896Mi"
          }
        }

        volume_mounts = [
          {
            name       = "staging_aws_scheduler-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_scheduler-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_scheduler-service_mysql-ro"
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
            port         = 8080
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
            port         = 8080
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


pubsub_config = {
  "scheduler-staging-data-pipeline-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "scheduler-staging-data-pipeline-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "scheduler-staging-data-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "scheduler-staging-data-pipeline-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      },
    ]
  },
  "scheduler-staging-data-pipeline-dlq" = {
    topic_name = "scheduler-staging-data-pipeline-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-staging-data-pipeline-dlq-subscription"
        service_account = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }

  "scheduler-staging-seat-reservation-questionnaire-notifier" = {
    service_project_id = "rbn-development"
    topic_name         = "scheduler-staging-seat-reservation-questionnaire-notifier"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "staging-covid-19-screening-app-seat-reservations-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "staging-covid-19-screening-app-seat-reservations-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      },
    ]
  },
  "scheduler-staging-seat-reservation-questionnaire-notifier-dlq" = {
    topic_name = "scheduler-staging-seat-reservation-questionnaire-notifier-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-staging-seat-reservation-questionnaire-notifier-dlq-subscription"
        service_account = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      }
    ]
  },
  "desk-checkin-reminders-intake-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "desk-checkin-reminders-intake-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "desk-checkin-reminders-intake-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "desk-checkin-reminders-intake-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      },
    ]
  },
  "desk-checkin-reminders-intake-staging-subscription-dlq" = {
    topic_name = "desk-checkin-reminders-intake-staging-subscription-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "desk-checkin-reminders-intake-staging-subscription-dlq-subscription"
        service_account = "scheduler-service@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
  "notifications-space-events-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "notifications-space-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    # pull_subscriptions = [
    #   {
    #     name                         = "notifications-space-events-staging"
    #     ack_deadline_seconds         = 10
    #     enable_exactly_once_delivery = true
    #     service_account              = "scheduler-service@rbn-development.iam.gserviceaccount.com"
    #   }
    # ]
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-scheduler-service-us-east4-neg"

serverless_negs = {
  "dev-scheduler-service-us-east4-neg" = {
    cloud_run_services = ["dev-scheduler-service-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-scheduler-service-us-east4-int-cert" = {
    domain_name = "scheduler.rahuldev.co"
    description = "Certificate for the scheduler-service internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-scheduler-service-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-scheduler-service-us-east4" = {
    serverless_neg_name = "dev-scheduler-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["scheduler.rahuldev.co"]
    path_matcher = "dev-scheduler-service-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-scheduler-service-us-east4"
      },
      # {
      #   paths = ["", ""]
      #   redirect = {
      #     path_redirect = ""
      #   }
      # }
    ]
  },
]
labels = {
  environment = "dev"
}
