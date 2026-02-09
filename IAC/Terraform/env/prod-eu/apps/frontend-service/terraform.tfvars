service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  frontend-service = {
    service_account_name = "frontend-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_frontend-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_frontend-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "frontend-service" = {
    service_name                  = "frontend-service"
    datadog_service_name          = "frontend-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "frontend-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "frontend-service"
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
        name = "prod_aws_frontend-service"
        secret = {
          secret = "prod_aws_frontend-service"
          items = {
            path    = "prod_aws_frontend-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_frontend-service"
        secret = {
          secret = "prod_eu_frontend-service"
          items = {
            path    = "prod_eu_frontend-service.json"
            version = "4"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-frontend-service-gar/frontend-service:production"
        container_name  = "frontend-service"
        ports = {
          container_port = 8097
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
            name       = "prod_aws_frontend-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_frontend-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 8097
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
            port         = 8097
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

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg-name = "prod-eu-frontend-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-frontend-service-eu-west3-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["frontend-service"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-frontend-service-cert"
managed_certificates = {
  "prod-eu-frontend-service-cert-pre-dns-cutover" = {
    domain_name              = "frontend.services.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-frontend-service-cert" = {
    domain_name              = "frontend.services.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-frontend-service-ext-lb-static-ip"
url_map_name            = "prod-eu-frontend-service-ext-lb"
path_matcher_name       = "prod-eu-frontend-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-frontend-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-frontend-service-ext-lb-forwarding-rule"

default_service_key = "frontend-service"

backend_buckets = {}

backend_services = {
  "frontend-service" = {
    service_name = "prod-eu-frontend-service-ext-lb-backend-service"
    neg_name     = "prod-eu-frontend-service-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}
