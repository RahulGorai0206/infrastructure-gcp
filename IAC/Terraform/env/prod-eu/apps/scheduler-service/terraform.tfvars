service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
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
    secret_name = "prod_eu_scheduler-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_scheduler-service-mysql-ro",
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
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-eu"
      purpose = "scheduler-service"
    }
    volumes = [
      {
        name = "prod_aws_scheduler-service"
        secret = {
          secret = "prod_aws_scheduler-service"
          items = {
            path    = "prod_aws_scheduler-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_scheduler-service"
        secret = {
          secret = "prod_eu_scheduler-service"
          items = {
            path    = "prod_eu_scheduler-service.json"
            version = "7"
          }
        }
      },
      {
        name = "prod_eu_scheduler-service-mysql-ro"
        secret = {
          secret = "prod_eu_scheduler-service-mysql-ro"
          items = {
            path    = "prod_eu_scheduler-service-mysql-ro.json"
            version = "3"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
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
            name       = "prod_eu_scheduler-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_eu_scheduler-service-mysql-ro"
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
      max_instance_count = 6
    }
  }
}


pubsub_config = {
  "scheduler-production-data-pipeline-queue" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "scheduler-production-data-pipeline-queue"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "scheduler-production-data-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "scheduler-production-data-pipeline-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      },
    ]
  },
  "scheduler-production-data-pipeline-dlq" = {
    topic_name = "scheduler-production-data-pipeline-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-production-data-pipeline-dlq-subscription"
        service_account = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      }
    ]
  },
  "scheduler-production-seat-reservation-questionnaire-notifier" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "scheduler-production-seat-reservation-questionnaire-notifier"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "production-covid-19-screening-app-seat-reservations-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "scheduler-production-seat-reservation-questionnaire-notifier-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      },
    ]

  },
  "scheduler-production-seat-reservation-questionnaire-notifier-dlq" = {
    topic_name = "scheduler-production-seat-reservation-questionnaire-notifier-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "scheduler-production-seat-reservation-questionnaire-notifier-dlq-subscription"
        service_account = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      }
    ]
  },
  "desk-checkin-reminders-intake-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "desk-checkin-reminders-intake-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "desk-checkin-reminders-intake-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "desk-checkin-reminders-intake-production-subscription-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      },
    ]
  },
  "desk-checkin-reminders-intake-production-subscription-dlq" = {
    topic_name = "desk-checkin-reminders-intake-production-subscription-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "desk-checkin-reminders-intake-production-subscription-dlq-subscription"
        service_account = "scheduler-service-sa@rahul-production-eu.iam.gserviceaccount.com"
      }
    ]
  },
  "notifications-space-events-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "notifications-space-events-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  }
}

/******************************************
  Serverless Neg configurations
*******************************************/

region   = "europe-west3"
neg-name = "prod-eu-scheduler-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-scheduler-service-eu-west3-neg" = {
    cloud_run_services = ["scheduler-service"]
  },
}

/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-scheduler-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-scheduler-service-pre-cutover-int-cert" = {
    domain_name              = "scheduler.services.prod-eu.rahuldev.co"
    description              = "Certificate for the scheduler-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-scheduler-service-int-cert" = {
    domain_name              = "scheduler.services.rahul.eu"
    description              = "Certificate for the scheduler-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-scheduler-service-eu-west3"

backends = {
  "prod-eu-scheduler-service-eu-west3" = {
    serverless_neg_name = "prod-eu-scheduler-service-eu-west3-neg"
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
