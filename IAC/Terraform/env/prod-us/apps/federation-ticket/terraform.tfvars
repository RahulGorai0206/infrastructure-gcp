host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-ticket = {
    service_account_name = "federation-ticket-sa"
  }
}



bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-tickets-us-east4-production",
    role   = "roles/storage.objectUser"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-ticket",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-ticket",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_federation-ticket-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-ticket" = {
    service_name                  = "federation-ticket"
    datadog_service_name          = "federation-ticket"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-ticket-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-ticket"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_federation-ticket"
        secret = {
          secret = "prod_aws_federation-ticket"
          items = {
            path    = "prod_aws_federation-ticket.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-ticket"
        secret = {
          secret = "prod_us_federation-ticket"
          items = {
            path    = "prod_us_federation-ticket.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-ticket-mysql-ro"
        secret = {
          secret = "prod_us_federation-ticket-mysql-ro"
          items = {
            path    = "prod_us_federation-ticket-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-ticket-gar/rahul-graphql-ticket:production"
        container_name  = "federation-ticket"
        ports = {
          container_port = 9745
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
            name       = "prod_aws_federation-ticket"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-ticket"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_federation-ticket-mysql-ro"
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
            port         = 9745
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9745
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-federation-ticket-us-east4-neg"

serverless_negs = {
  "prod-us-federation-ticket-us-east4-neg" = {
    cloud_run_services = ["federation-ticket"]
  },
}



/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-federation-ticket-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-federation-ticket-pre-cutover-int-cert" = {
    domain_name              = "ticket.prod-us.rahuldev.co"
    description              = "Certificate for the federation-ticket internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-federation-ticket-int-cert" = {
    domain_name              = "ticket.rahul.com"
    description              = "Certificate for the federation-ticket internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-federation-ticket-us-east4"

backends = {
  "prod-us-federation-ticket-us-east4" = {
    serverless_neg_name = "prod-us-federation-ticket-us-east4-neg"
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
