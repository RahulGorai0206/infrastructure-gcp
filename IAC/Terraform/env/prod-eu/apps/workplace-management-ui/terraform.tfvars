service_project_id = "rahul-production-eu"
host_project_id    = "rahul-management"
# cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
# cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  workplace-management-ui = {
    service_account_name = "workplace-management-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_workplace-management-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_workplace-management-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "workplace-management-ui" = {
    service_name                  = "workplace-management-ui"
    datadog_service_name          = "workplace-management-ui"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "workplace-management-ui@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "workplace-management-ui"
    }
    volumes = [
      {
        name = "prod_aws_workplace-management-ui"
        secret = {
          secret = "prod_aws_workplace-management-ui"
          items = {
            path    = "prod_aws_workplace-management-ui.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_workplace-management-ui"
        secret = {
          secret = "prod_eu_workplace-management-ui"
          items = {
            path    = "prod_eu_workplace-management-ui.json"
            version = "5"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-workplace-management-ui-gar/workplace-management-ui:production"
        container_name  = "workplace-management-ui"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_workplace-management-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_workplace-management-ui"
            mount_path = "/etc/env-secrets.d/02_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8080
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
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "europe-west3"
neg-name = "prod-eu-workplace-management-ui-eu-west3-neg"

serverless_negs = {
  "prod-eu-workplace-management-ui-eu-west3-neg" = {
    cloud_run_services = ["workplace-management-ui"]
  },
}
