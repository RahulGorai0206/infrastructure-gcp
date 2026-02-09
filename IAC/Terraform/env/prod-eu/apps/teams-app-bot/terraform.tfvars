service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

service_account_configs = {
  teams-app-bot = {
    service_account_name = "teams-app-bot-sa"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "rahul-notifications-bot-to-teams-app-bot-production-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "visit-to-teams-app-bot-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_teams-app-bot",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_teams-app-bot",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "teams-app-bot" = {
    service_name                  = "teams-app-bot"
    datadog_service_name          = "teams-app-bot"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "teams-app-bot-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "teams-app-bot"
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
        name = "prod_aws_teams-app-bot"
        secret = {
          secret = "prod_aws_teams-app-bot"
          items = {
            path    = "prod_aws_teams-app-bot.json"
            version = "5"
          }
        }
      },
      {
        name = "prod_eu_teams-app-bot"
        secret = {
          secret = "prod_eu_teams-app-bot"
          items = {
            path    = "prod_eu_teams-app-bot.json"
            version = "20"
          }
        }
      }
    ]
    containers = [
      {
        container_name  = "teams-app-bot"
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-teams-app-bot-gar/teams-app-bot:production"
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
            name       = "prod_aws_teams-app-bot"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_teams-app-bot"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 20
          period_seconds        = 20
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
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
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 6
    }
  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "rahul-notifications-bot-production" = {
    topic_name = "rahul-notifications-bot-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-notifications-bot-to-teams-app-bot-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-notifications-bot-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "rahul-notifications-bot-production-dlq" = {
    topic_name = "rahul-notifications-bot-production-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul-notifications-bot-to-teams-app-bot-production-dlq-subscription"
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
        name                         = "visit-to-teams-app-bot-production-subscription"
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
        name = "visit-to-teams-app-bot-production-dlq-subscription"
      }
    ]
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg_name = "prod-eu-teams-app-bot-eu-west3-neg"

serverless_negs = {
  "prod-eu-teams-app-bot-eu-west3-neg" = {
    cloud_run_services = ["teams-app-bot"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-teams-app-bot-cert"
managed_certificates = {
  "prod-eu-teams-app-bot-cert-pre-dns-cutover" = {
    domain_name              = "teams-app-bot.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-teams-app-bot-cert" = {
    domain_name              = "teams-app-bot.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  },
  "prod-eu-teams-app-cert-pre-dns-cutover" = {
    domain_name              = "teams-app.services.prod-eu.rahuldev.co"
    description              = "Pre-cutover certificate for Teams App"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-teams-app-cert" = {
    domain_name              = "teams-app.services.rahul.eu"
    description              = "Production certificate for teams-app"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  },
  "prod-eu-teams-app-root-cert-pre-dns-cutover" = {
    domain_name              = "teams-app.prod-eu.rahuldev.co"
    description              = "Pre-cutover certificate for Teams App Root"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-teams-app-root-cert" = {
    domain_name              = "teams-app.rahul.eu"
    description              = "Production certificate for teams-app root"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-teams-app-bot-ext-lb-static-ip"
url_map_name            = "prod-eu-teams-app-bot-ext-lb-url-map"
path_matcher_name       = "prod-eu-teams-app-bot-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-teams-app-bot-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-teams-app-bot-ext-lb-forwarding-rule"

default_service_key = "teams-app-bot"

backend_buckets = {}

backend_services = {
  "teams-app-bot" = {
    service_name = "prod-eu-teams-app-bot-ext-lb-backend-service"
    neg_name     = "prod-eu-teams-app-bot-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  },
  "teams-app-ui" = {
    service_name = "prod-eu-teams-app-ui-ext-lb-backend-service-shared"
    neg_name     = "prod-eu-teams-app-ui-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules = [
      {
        priority = 10
        paths = [
          "/ui",
          "/ui/{path=**}"
        ]
      }
    ]
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-teams-app-bot-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_managed_certificates = {
  "prod-eu-teams-app-bot-pre-cutover-int-cert" = {
    domain_name              = "teams-app-bot-internal.prod-eu.rahuldev.co"
    description              = "Certificate for the teams-app-bot internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-teams-app-bot-int-cert" = {
    domain_name              = "teams-app-bot-internal.rahul.eu"
    description              = "Certificate for the teams-app-bot internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

int_default_service_key = "prod-eu-teams-app-bot-eu-west3"

backends = {
  "prod-eu-teams-app-bot-eu-west3" = {
    serverless_neg_name = "prod-eu-teams-app-bot-eu-west3-neg"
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
