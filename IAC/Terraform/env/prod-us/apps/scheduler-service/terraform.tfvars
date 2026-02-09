service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  scheduler-service = {
    service_account_name = "scheduler-service-sa"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "scheduler-production-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "desk-checkin-reminders-intake-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "notifications-space-events-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-04" = {
      topic_name = "scheduler-production-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "production-covid-19-screening-app-seat-reservations-subscription"
      role              = "roles/pubsub.subscriber"
    },
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_scheduler-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_scheduler-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_scheduler-service-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "scheduler-service" = {
    service_name                  = "scheduler-service"
    datadog_service_name          = "scheduler-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "scheduler-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "scheduler-service"
    }
    volumes = [
      {
        name = "prod_aws_scheduler-service"
        secret = {
          secret = "prod_aws_scheduler-service"
          items = {
            path    = "prod_aws_scheduler-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_scheduler-service"
        secret = {
          secret = "prod_us_scheduler-service"
          items = {
            path    = "prod_eu_scheduler-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_scheduler-service-mysql-ro"
        secret = {
          secret = "prod_us_scheduler-service-mysql-ro"
          items = {
            path    = "prod_eu_scheduler-service-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-scheduler-service-gar/scheduler-service:production"
        container_name  = "scheduler-service"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_scheduler-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_scheduler-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_scheduler-service-mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "2000m"
            memory = "4Gi"
          }
        }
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
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }
  }
}


pubsub_config = {
  "scheduler-production-data-pipeline-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "scheduler-production-data-pipeline-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "scheduler-production-data-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "scheduler-production-data-pipeline-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service-sa@rahul-production-us.iam.gserviceaccount.com"
      },
    ]
  },
  "scheduler-production-data-pipeline-dlq" = {
    topic_name = "scheduler-production-data-pipeline-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-production-data-pipeline-dlq-subscription"
        service_account = "scheduler-service-sa@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  },
  "scheduler-production-seat-reservation-questionnaire-notifier" = {
    service_project_id = "rahul-production-us"
    topic_name         = "scheduler-production-seat-reservation-questionnaire-notifier"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "production-covid-19-screening-app-seat-reservations-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "scheduler-production-seat-reservation-questionnaire-notifier-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service-sa@rahul-production-us.iam.gserviceaccount.com"
      },
    ]

  },
  "scheduler-production-seat-reservation-questionnaire-notifier-dlq" = {
    topic_name = "scheduler-production-seat-reservation-questionnaire-notifier-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-production-seat-reservation-questionnaire-notifier-dlq-subscription"
        service_account = "scheduler-service-sa@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  },
  "notifications-space-events-production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "notifications-space-events-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

/******************************************
  Serverless Neg configurations
*******************************************/

region   = "us-east4"
neg_name = "prod-us-scheduler-service-us-east4-neg"

serverless_negs = {
  "prod-us-scheduler-service-us-east4-neg" = {
    cloud_run_services = ["scheduler-service"]
  },
}

/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-scheduler-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-scheduler-service-pre-cutover-int-cert" = {
    domain_name              = "scheduler.services.prod-us.rahuldev.co"
    description              = "Certificate for the scheduler-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-scheduler-service-int-cert" = {
    domain_name              = "scheduler.services.rahul.com"
    description              = "Certificate for the scheduler-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

default_service_key = "prod-us-scheduler-service-us-east4"

backends = {
  "prod-us-scheduler-service-us-east4" = {
    serverless_neg_name = "prod-us-scheduler-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 10,
        paths    = ["/*"]
      }
    ]
  }
}
