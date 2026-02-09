service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_mobile-map",
    role        = "roles/secretmanager.secretAccessor"
  },
}

cloud_run = {
  "mobile-map-service" = {
    service_name                  = "mobile-map-service"
    datadog_service_name          = "mobile-map-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "mobile-map-service@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "mobile-map-service"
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
        name = "prod_us_mobile-map"
        secret = {
          secret = "prod_us_mobile-map"
          items = {
            path    = "prod_us_mobile-map.json"
            version = "latest"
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
            name       = "prod_us_mobile-map"
            mount_path = "/etc/env-secrets.d/01_secrets"
          }
        ]

        resources = {
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 1
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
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
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "prod-us-mobile-map-service-us-east4-neg"

serverless_negs = {
  "prod-us-mobile-map-service-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["mobile-map-service"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

host_project_id         = "rahul-management"
address_name            = "prod-us-mobile-map-service-ext-lb-static-ip"
url_map_name            = "prod-us-mobile-map-service-ext-lb"
path_matcher_name       = "prod-us-mobile-map-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-mobile-map-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-mobile-map-service-ext-lb-forwarding-rule"

certificate_name = "prod-us-mobile-map-service-cert"

managed_certificates = {
  "prod-us-mobile-map-service-cert-pre-dns-cutover" = {
    domain_name              = "mobile-map.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-us-mobile-map-service-cert" = {
    domain_name              = "mobile-map.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "mobile-map-service"

backend_buckets = {}

backend_services = {
  "mobile-map-service" = {
    service_name = "prod-us-mobile-map-service-ext-lb-backend-service"
    neg_name     = "prod-us-mobile-map-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/******************************************
  Internal Load Balancer Configuration
*******************************************/


int_managed_certificates = {
  "prod-us-mobile-map-service-internal-us-east4-int-cert" = {
    domain_name              = "mobile-map-internal.prod-us.rahuldev.co"
    description              = "Certificate for the mobile-map-service internal domain"
    create_dns_record        = true
    create_validation_record = true
  },
}

backends = {
  "prod-us-mobile-map-service-us-east4-int" = {
    serverless_neg_name = "prod-us-mobile-map-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 10
        paths    = ["/*"]
      }
    ]
  }
}



labels = {
  environment = "prod-us"
}
network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
int_lb_name       = "prod-us-mobile-map-service-us-east4-int-lb"

int_default_service_key = "prod-us-mobile-map-service-us-east4-int"
