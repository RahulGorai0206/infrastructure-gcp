service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-draft = {
    service_account_name = "federation-draft-sa"
  }
}



pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "draft-event-listener-prod-eu"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "draft-event-listener-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

pubsub_config = {
  "draft-event-listener-production" = {
    topic_name   = "draft-event-listener-production"
    create_topic = true
    topic_labels = {
      env    = "prod-eu"
      region = "europe-west3"
    }
    pull_subscriptions = [
      {
        name                         = "draft-event-listener-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "draft-event-listener-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "federation-draft-sa@rahul-production-eu.iam.gserviceaccount.com"
      }
    ]
  },
  "draft-event-listener-production-dlq" = {
    topic_name   = "draft-event-listener-production-dlq"
    create_topic = true
    topic_labels = {
      env    = "prod-eu"
      region = "europe-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "draft-event-listener-production-dlq-subscription"
        service_account = "federation-draft-sa@rahul-production-eu.iam.gserviceaccount.com"
      }
    ]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-draft-postgres-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_eu_federation-draft-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-draft" = {
    service_name                  = "federation-draft"
    datadog_service_name          = "federation-draft"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-draft-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-draft"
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
        name = "prod_aws_federation-draft"
        secret = {
          secret = "prod_aws_federation-draft"
          items = {
            path    = "prod_aws_federation-draft.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-draft-postgres-ro"
        secret = {
          secret = "prod_eu_federation-draft-postgres-ro"
          items = {
            path    = "prod_eu_federation-draft-postgres-ro.json"
            version = "3"
          }
        }
      },
      {
        name = "prod_eu_federation-draft"
        secret = {
          secret = "prod_eu_federation-draft"
          items = {
            path    = "prod_eu_federation-draft.json"
            version = "9"
          }
        }
      },
      {
        name = "prod_eu_federation-draft-mysql-ro"
        secret = {
          secret = "prod_eu_federation-draft-mysql-ro"
          items = {
            path    = "prod_eu_federation-draft-mysql-ro.json"
            version = "5"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-draft-gar/federation-draft:production"
        container_name  = "federation-draft"
        ports = {
          container_port = 9747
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
            name       = "prod_aws_federation-draft"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-draft-postgres-ro"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_eu_federation-draft"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
          {
            name       = "prod_eu_federation-draft-mysql-ro"
            mount_path = "/etc/env-secrets.d/40_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 9747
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
            port         = 9747
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 8
    }
  }
}

# /********************************************
#   Details of Serverless Neg Configurations
# *********************************************/

region   = "europe-west3"
neg-name = "prod-eu-federation-draft-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-draft-eu-west3-neg" = {
    cloud_run_services = ["federation-draft"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-federation-draft-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-draft-pre-cutover-int-cert" = {
    domain_name              = "draft.prod-eu.rahuldev.co"
    description              = "Certificate for the federation-draft internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-draft-int-cert" = {
    domain_name              = "draft.rahul.eu"
    description              = "Certificate for the federation-draft internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-draft-eu-west3"

backends = {
  "prod-eu-federation-draft-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-draft-eu-west3-neg"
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
