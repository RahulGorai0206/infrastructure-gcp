host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-inventory = {
    service_account_name = "federation-inventory"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-inventory",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-inventory",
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
  "federation-inventory" = {
    service_name                  = "federation-inventory"
    datadog_service_name          = "federation-inventory"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-inventory@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-inventory"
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
        name = "prod_aws_federation-inventory"
        secret = {
          secret = "prod_aws_federation-inventory"
          items = {
            path    = "prod_aws_federation-inventory.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-inventory"
        secret = {
          secret = "prod_us_federation-inventory"
          items = {
            path    = "prod_us_federation-inventory.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-inventory-gar/rahul-graphql-inventory:production"
        container_name  = "federation-inventory"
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
            name       = "prod_aws_federation-inventory"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-inventory"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 8
    }

  }
}

# /********************************************
#   Details of Serverless Neg Configurations
# *********************************************/

region   = "us-east4"
neg_name = "prod-us-federation-inventory-us-east4-neg"

serverless_negs = {
  "prod-us-federation-inventory-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["federation-inventory"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-federation-inventory-cert"
managed_certificates = {
  "prod-us-federation-inventory-cert-pre-dns-cutover" = {
    domain_name              = "inventory.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-federation-inventory-cert" = {
    domain_name              = "inventory.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-federation-inventory-ext-lb-static-ip"
url_map_name            = "prod-us-federation-inventory-ext-lb"
path_matcher_name       = "prod-us-federation-inventory-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-federation-inventory-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-federation-inventory-ext-lb-forwarding-rule"

default_service_key = "federation-inventory"

backend_buckets = {}

backend_services = {
  "federation-inventory" = {
    service_name = "prod-us-federation-inventory-ext-lb-backend-service"
    neg_name     = "prod-us-federation-inventory-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-federation-inventory-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-federation-inventory-pre-cutover-int-cert" = {
    domain_name              = "inventory-internal.prod-us.rahuldev.co"
    description              = "Certificate for the federation-inventory internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-federation-inventory-int-cert" = {
    domain_name              = "inventory-internal.rahul.com"
    description              = "Certificate for the federation-inventory internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

int_default_service_key = "prod-us-federation-inventory-us-east4"

backends = {
  "prod-us-federation-inventory-us-east4" = {
    serverless_neg_name = "prod-us-federation-inventory-us-east4-neg"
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
