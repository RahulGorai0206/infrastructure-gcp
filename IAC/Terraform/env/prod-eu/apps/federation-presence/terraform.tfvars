host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-presence = {
    service_account_name = "federation-presence-sa"
  }
}



pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "user-presence-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-presence",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-presence",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-presence" = {
    service_name                  = "federation-presence"
    datadog_service_name          = "federation-presence"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-presence-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-presence"
    }
    volumes = [
      {
        name = "prod_aws_federation-presence"
        secret = {
          secret = "prod_aws_federation-presence"
          items = {
            path    = "prod_aws_federation-presence.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-presence"
        secret = {
          secret = "prod_eu_federation-presence"
          items = {
            path    = "prod_eu_federation-presence.json"
            version = "8"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-presence-gar/federation-presence:production"
        container_name  = "federation-presence"
        ports = {
          container_port = 9744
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
            name       = "prod_aws_federation-presence"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-presence"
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
            port         = 9744
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9744
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "user-presence-production" = {
    topic_name = "user-presence-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  },
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg-name = "prod-eu-federation-presence-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-presence-eu-west3-neg" = {
    cloud_run_services = ["federation-presence"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-federation-presence-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-presence-pre-cutover-int-cert" = {
    domain_name              = "presence.prod-eu.rahuldev.co"
    description              = "Certificate for the federation-presence internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-presence-int-cert" = {
    domain_name              = "presence.rahul.eu"
    description              = "Certificate for the federation-presence internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-presence-eu-west3"

backends = {
  "prod-eu-federation-presence-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-presence-eu-west3-neg"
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
