host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  extensions-service-v2 = {
    service_account_name = "extensions-service-v2-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_extensions-service-v2",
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
  "extensions-service-v2" = {
    service_name                  = "extensions-service-v2"
    datadog_service_name          = "extensions-service-v2"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "extensions-service-v2-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "extensions-service-v2"
    }
    volumes = [
      {
        name = "prod_aws_extensions-service-v2"
        secret = {
          secret = "prod_aws_extensions-service-v2"
          items = {
            path    = "prod_aws_extensions-service-v2.json"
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
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-extensions-service-v2-gar/extensions-service-v2:production"
        container_name  = "extensions-service-v2"
        ports = {
          container_port = 3020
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
            name       = "prod_aws_extensions-service-v2"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_extensions-service-v2"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 3020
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
            port         = 3020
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
neg_name = "prod-us-extensions-service-v2-us-east4-neg"

serverless_negs = {
  "prod-us-extensions-service-v2-us-east4-neg" = {
    cloud_run_services = ["extensions-service-v2"]
  }
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-extensions-service-v2-cert"
managed_certificates = {
  "prod-us-extensions-service-v2-cert-pre-dns-cutover" = {
    domain_name              = "extensions-v2.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-extensions-service-v2-cert" = {
    domain_name              = "extensions-v2.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-extensions-service-v2-ext-lb-static-ip"
url_map_name            = "prod-us-extensions-service-v2-ext-lb"
path_matcher_name       = "prod-us-extensions-service-v2-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-extensions-service-v2-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-extensions-service-v2-ext-lb-forwarding-rule"

default_service_key = "extensions-service-v2"

backend_buckets = {}

backend_services = {
  "extensions-service-v2" = {
    service_name = "prod-us-extensions-service-v2-ext-lb-backend-service"
    neg_name     = "prod-us-extensions-service-v2-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
