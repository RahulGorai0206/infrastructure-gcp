service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  user-upload-ui = {
    service_account_name = "user-upload-ui-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_user-upload-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_user-upload-ui",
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
  "user-upload-ui" = {
    service_name                  = "user-upload-ui"
    datadog_service_name          = "user-upload-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "user-upload-ui-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "user-upload-ui"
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
        name = "prod_aws_user-upload-ui"
        secret = {
          secret = "prod_aws_user-upload-ui"
          items = {
            path    = "prod_aws_user-upload-ui.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_user-upload-ui"
        secret = {
          secret = "prod_us_user-upload-ui"
          items = {
            path    = "prod_us_user-upload-ui.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-ui-gar/user-upload-ui:production"
        container_name  = "user-upload-ui"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_user-upload-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_user-upload-ui"
            mount_path = "/etc/env-secrets.d/20_secrets"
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
          timeout_seconds       = 2
          period_seconds        = 60
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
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
neg_name = "prod-us-user-upload-ui-us-east4-neg"

serverless_negs = {
  "prod-us-user-upload-ui-us-east4-neg" = {
    cloud_run_services = ["user-upload-ui"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-user-upload-ui-cert"
managed_certificates = {
  "prod-us-user-upload-ui-cert-pre-dns-cutover" = {
    domain_name              = "user-upload-ui.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-user-upload-ui-cert" = {
    domain_name              = "user-upload-ui.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-user-upload-ui-ext-lb-static-ip"
url_map_name            = "prod-us-user-upload-ui-ext-lb"
path_matcher_name       = "prod-us-user-upload-ui-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-user-upload-ui-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-user-upload-ui-ext-lb-forwarding-rule"

default_service_key = "user-upload-ui"

backend_buckets = {}

backend_services = {
  "user-upload-ui" = {
    service_name = "prod-us-user-upload-ui-ext-lb-backend-service"
    neg_name     = "prod-us-user-upload-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
