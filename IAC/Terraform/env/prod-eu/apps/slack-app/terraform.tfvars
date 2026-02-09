host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  slack-app = {
    service_account_name = "slack-app-sa"
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "rahul-notifications-bot-production" = {
    topic_name   = "rahul-notifications-bot-production"
    create_topic = false
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-notifications-bot-to-slack-app-bot-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-notifications-bot-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "rahul-notifications-bot-production-dlq" = {
    topic_name   = "rahul-notifications-bot-production-dlq"
    create_topic = false
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul-notifications-bot-to-slack-app-bot-production-dlq-subscription"
      }
    ]
  },
  "visit-events-production" = {
    topic_name   = "visit-events-production"
    create_topic = false
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "visit-to-slack-app-bot-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "visit-events-production-dlq" = {
    topic_name   = "visit-events-production-dlq"
    create_topic = false
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-to-slack-app-bot-production-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

pubsub_iam_bindings = {
  subscription_bindings = {
    "pubsub-subscriber-1" = {
      subscription_name = "rahul-notifications-bot-to-slack-app-bot-production-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "pubsub-subscriber-2" = {
      subscription_name = "visit-to-slack-app-bot-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_slack-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_slack-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "slack-app" = {
    service_name                  = "slack-app"
    datadog_service_name          = "slack-app"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "slack-app-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "slack-app"
    }
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_slack-app"
        secret = {
          secret = "prod_aws_slack-app"
          items = {
            path    = "prod_aws_slack-app.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_slack-app"
        secret = {
          secret = "prod_eu_slack-app"
          items = {
            path    = "prod_eu_slack-app.json"
            version = "10"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-slack-app-gar/slack-app:production"
        container_name  = "slack-app"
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
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "prod_aws_slack-app"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_slack-app"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 5
          timeout_seconds       = 10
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
      max_instance_count = 7
    }
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "europe-west3"
neg_name = "prod-eu-slack-app-eu-west3-neg"

serverless_negs = {
  "prod-eu-slack-app-eu-west3-neg" = {
    cloud_run_services = ["slack-app"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-slack-app-cert"
managed_certificates = {
  "prod-eu-slack-app-cert-pre-dns-cutover" = {
    domain_name              = "slack-app-bot.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-slack-app-cert" = {
    domain_name              = "slack-app-bot.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-slack-app-ext-lb-static-ip"
url_map_name            = "prod-eu-slack-app-ext-lb"
path_matcher_name       = "prod-eu-slack-app-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-slack-app-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-slack-app-ext-lb-forwarding-rule"

default_service_key = "slack-app"

backend_buckets = {}

backend_services = {
  "slack-app" = {
    service_name = "prod-eu-slack-app-ext-lb-backend-service"
    neg_name     = "prod-eu-slack-app-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}
