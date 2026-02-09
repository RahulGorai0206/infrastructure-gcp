service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  graphql-federation-user = {
    service_account_name = "graphql-federation-user-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-user",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-user",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_federation-user-mysql-rw",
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
      topic_name = "production-federation-user"
      role       = "roles/pubsub.publisher"
    }
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "graphql-federation-user" = {
    service_name                  = "graphql-federation-user"
    datadog_service_name          = "graphql-federation-user"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "graphql-federation-user-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "graphql-federation-user"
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
        name = "prod_aws_federation-user"
        secret = {
          secret = "prod_aws_federation-user"
          items = {
            path    = "prod_aws_federation-user.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-user"
        secret = {
          secret = "prod_eu_federation-user"
          items = {
            path    = "prod_eu_federation-user.json"
            version = "10"
          }
        }
      },
      {
        name = "prod_eu_federation-user-mysql-rw"
        secret = {
          secret = "prod_eu_federation-user-mysql-rw"
          items = {
            path    = "prod_eu_federation-user-mysql-rw.json"
            version = "3"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-user-gar/rahul-graphql-user:production"
        container_name  = "graphql-federation-user"
        ports = {
          container_port = 9733
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        volume_mounts = [
          {
            name       = "prod_aws_federation-user"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-user"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_eu_federation-user-mysql-rw"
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
            path         = "/_healthz"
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
      max_instance_count = 7
    }
  }
}


/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "production-federation-user" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "production-federation-user"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "reservation-events-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "reservation-events-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "production-federation-user-dlq" = {
    topic_name = "production-federation-user-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "prouction-federation-user-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

neg_name = "prod-eu-graphql-federation-user-eu-west3-neg"
region   = "europe-west3"
serverless_negs = {
  "prod-eu-graphql-federation-user-eu-west3-neg" = {
    cloud_run_services = ["graphql-federation-user"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-graphql-federation-user-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-graphql-federation-user-pre-cutover-int-cert" = {
    domain_name              = "user.prod-eu.rahuldev.co"
    description              = "Certificate for the graphql-federation-user internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-graphql-federation-user-int-cert" = {
    domain_name              = "user.rahul.eu"
    description              = "Certificate for the graphql-federation-user internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-graphql-federation-user-eu-west3"

backends = {
  "prod-eu-graphql-federation-user-eu-west3" = {
    serverless_neg_name = "prod-eu-graphql-federation-user-eu-west3-neg"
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
