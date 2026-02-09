service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-integrations = {
    service_account_name = "federation-integrations"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-integrations",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-integrations",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# pubsub_iam_bindings = {
#   topic_bindings = {
#     "topic-publisher-01" = {
#       topic_name = "integrations-events-production"
#       role       = "roles/pubsub.publisher"
#     },
#     "topic-publisher-02" = {
#       topic_name = "integrations-events-production-dlq"
#       role       = "roles/pubsub.publisher"
#     }
#   },
#   subscription_bindings = {
#     "sub-listener-01" = {
#       subscription_name = "integrations-events-subscription"
#       role              = "roles/pubsub.subscriber"
#     },
#     "sub-listener-02" = {
#       subscription_name = "integrations-events-production-dlq-subscription"
#       role              = "roles/pubsub.subscriber"
#     }
#   }
# }

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "integrations-events-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "integrations-events-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "integrations-events-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "integrations-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "integrations-events-production-dlq" = {
    topic_name = "integrations-events-production-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "integrations-events-production-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-integrations" = {
    service_name                  = "federation-integrations"
    datadog_service_name          = "federation-integrations"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-integrations@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-integrations"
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
        name = "prod_aws_federation-integrations"
        secret = {
          secret = "prod_aws_federation-integrations"
          items = {
            path    = "prod_aws_federation-integrations.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-integrations"
        secret = {
          secret = "prod_eu_federation-integrations"
          items = {
            path    = "prod_eu_federation-integrations.json"
            version = "2"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-integrations-gar/federation-integrations:production"
        container_name  = "federation-integrations"
        ports = {
          container_port = 9733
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
            name       = "prod_aws_federation-integrations"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-integrations"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 9733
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
            port         = 9733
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

# /********************************************
#   Details of Serverless Neg Configurations
# *********************************************/

region   = "europe-west3"
neg-name = "prod-eu-federation-integrations-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-integrations-eu-west3-neg" = {
    cloud_run_services = ["federation-integrations"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-federation-integrations-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-integrations-pre-cutover-int-cert" = {
    domain_name              = "integrations.prod-eu.rahuldev.co"
    description              = "Certificate for the integrations internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-integrations-int-cert" = {
    domain_name              = "integrations.rahul.eu"
    description              = "Certificate for the integrations internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-integrations-eu-west3"

backends = {
  "prod-eu-federation-integrations-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-integrations-eu-west3-neg"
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
