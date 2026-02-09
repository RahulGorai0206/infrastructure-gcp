service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  user-upload-service = {
    service_account_name = "user-upload-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_user-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_user-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_user-upload-service-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "user-upload-service" = {
    service_name                  = "user-upload-service"
    datadog_service_name          = "user-upload-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "user-upload-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "user-upload-service"
    }
    volumes = [
      {
        name = "prod_aws_user-upload-service"
        secret = {
          secret = "prod_aws_user-upload-service"
          items = {
            path    = "prod_aws_user-upload-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_user-upload-service"
        secret = {
          secret = "prod_us_user-upload-service"
          items = {
            path    = "prod_us_user-upload-service.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-service-gar/user-upload-service:production"
        container_name  = "user-upload-service"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_user-upload-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_user-upload-service"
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
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 5
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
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
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-user-upload-service-us-east4-neg"

serverless_negs = {
  "prod-us-user-upload-service-us-east4-neg" = {
    cloud_run_services = ["user-upload-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-user-upload-service-cert"
managed_certificates = {
  "prod-us-user-upload-service-cert-pre-dns-cutover" = {
    domain_name              = "user-upload.production.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-user-upload-service-cert" = {
    domain_name              = "user-upload.production.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "prod-us-user-upload-service-ext-lb-static-ip"
url_map_name            = "prod-us-user-upload-service-ext-lb"
path_matcher_name       = "prod-us-user-upload-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-user-upload-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-user-upload-service-ext-lb-forwarding-rule"

default_service_key = "user-upload-service"

backend_buckets = {}

backend_services = {
  "user-upload-service" = {
    service_name = "prod-us-user-upload-service-ext-lb-backend-service"
    neg_name     = "prod-us-user-upload-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
