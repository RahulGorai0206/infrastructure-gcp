host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_federation-presence",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-presence-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-presence"
    }
    volumes = [
      {
        name = "prod_aws_federation-presence"
        secret = {
          secret = "prod_aws_federation-presence"
          items = {
            path    = "prod_aws_federation-presence.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-presence"
        secret = {
          secret = "prod_us_federation-presence"
          items = {
            path    = "prod_us_federation-presence.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-presence-gar/rahul-graphql-presence:production"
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
            name       = "prod_us_federation-presence"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 5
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
      env    = "prod-us"
      region = "us-east4"
    }
  },
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-federation-presence-us-east4-neg"

serverless_negs = {
  "prod-us-federation-presence-us-east4-neg" = {
    cloud_run_services = ["federation-presence"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-federation-presence-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-federation-presence-pre-cutover-int-cert" = {
    domain_name              = "presence.prod-us.rahuldev.co"
    description              = "Certificate for the federation-presence internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-federation-presence-int-cert" = {
    domain_name              = "presence.rahul.com"
    description              = "Certificate for the federation-presence internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

default_service_key = "prod-us-federation-presence-us-east4"

backends = {
  "prod-us-federation-presence-us-east4" = {
    serverless_neg_name = "prod-us-federation-presence-us-east4-neg"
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
