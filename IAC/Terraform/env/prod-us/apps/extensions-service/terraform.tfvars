service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Service Account Variables
*******************************************/

service_account_configs = {
  extensions-service = {
    service_account_name = "extensions-service-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_extensions-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_extensions-service-v2",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "extensions-service" = {
    service_name                  = "extensions-service"
    datadog_service_name          = "extensions-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "extensions-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "extensions-service"
    }
    volumes = [
      {
        name = "prod_aws_extensions-service"
        secret = {
          secret = "prod_aws_extensions-service"
          items = {
            path    = "prod_aws_extensions-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_extensions-service-v2"
        secret = {
          secret = "prod_us_extensions-service-v2"
          items = {
            path    = "prod_us_extensions-service-v2.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-extensions-service-gar/rahul-extensions:lts-v4.x.x-708dfae-20251118T135346Z"
        container_name  = "rahul-extensions-service"
        ports = {
          container_port = 4877
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_extensions-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_extensions-service-v2"
            mount_path = "/etc/env-secrets.d/20_secrets"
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
            path         = "/_statusz"
            port         = 4877
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 30
          period_seconds        = 30
          failure_threshold     = 240
          http_get = {
            path         = "/_healthz"
            port         = 4877
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-extensions-service-us-east4-neg"

serverless_negs = {
  "prod-us-extensions-service-us-east4-neg" = {
    cloud_run_services = ["extensions-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-extensions-service-cert"
managed_certificates = {
  "prod-us-extensions-service-cert-pre-dns-cutover" = {
    domain_name              = "extensions.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-extensions-service-cert" = {
    domain_name              = "extensions.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-extensions-service-ext-lb-static-ip"
url_map_name            = "prod-us-extensions-service-ext-lb"
path_matcher_name       = "prod-us-extensions-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-extensions-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-extensions-service-ext-lb-forwarding-rule"

default_service_key = "extensions-service"

backend_buckets = {}

backend_services = {
  "extensions-service" = {
    service_name = "prod-us-extensions-service-ext-lb-backend-service"
    neg_name     = "prod-us-extensions-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
