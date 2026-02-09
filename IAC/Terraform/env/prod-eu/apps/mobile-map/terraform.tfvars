service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


service_account_configs = {
  mobile-map-service = {
    service_account_name = "mobile-map-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_mobile-map",
    role        = "roles/secretmanager.secretAccessor"
  },
}

cloud_run = {
  "mobile-map-service" = {
    service_name                  = "mobile-map-service"
    datadog_service_name          = "mobile-map-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "mobile-map-service@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "mobile-map-service"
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
        name = "prod_eu_mobile-map"
        secret = {
          secret = "prod_eu_mobile-map"
          items = {
            path    = "prod_eu_mobile-map.json"
            version = "1"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-mobile-map-gar/mobile-map:production"
        container_name  = "mobile-map-service"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_eu_mobile-map"
            mount_path = "/etc/env-secrets.d/01_secrets"
          }
        ]

        resources = {
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "1024Mi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 10
          period_seconds        = 10
          failure_threshold     = 5
          http_get = {
            path         = "/statusz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 10
          period_seconds        = 10
          failure_threshold     = 5
          http_get = {
            path         = "/healthz"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 2
      max_instance_count = 7
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "europe-west3"
neg-name = "prod-eu-mobile-map-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-mobile-map-service-eu-west3-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["mobile-map-service"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

host_project_id         = "rahul-management"
address_name            = "prod-eu-mobile-map-service-ext-lb-static-ip"
url_map_name            = "prod-eu-mobile-map-service-ext-lb"
path_matcher_name       = "prod-eu-mobile-map-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-mobile-map-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-mobile-map-service-ext-lb-forwarding-rule"

certificate_name = "prod-eu-mobile-map-service-cert"

managed_certificates = {
  "prod-eu-mobile-map-service-cert-pre-dns-cutover" = {
    domain_name              = "mobile-map.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-eu-mobile-map-service-cert" = {
    domain_name              = "mobile-map.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "mobile-map-service"

backend_buckets = {}

backend_services = {
  "mobile-map-service" = {
    service_name = "prod-eu-mobile-map-service-ext-lb-backend-service"
    neg_name     = "prod-eu-mobile-map-service-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}
