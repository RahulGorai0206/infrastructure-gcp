service_project_id = "rahul-production-us"
host_project_id    = "rahul-management"
# cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_workplace-management-ui",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "workplace-management-ui@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "workplace-management-ui"
    }
    volumes = [
      {
        name = "prod_aws_workplace-management-ui"
        secret = {
          secret = "prod_aws_workplace-management-ui"
          items = {
            path    = "prod_aws_workplace-management-ui.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_workplace-management-ui"
        secret = {
          secret = "prod_us_workplace-management-ui"
          items = {
            path    = "prod_us_workplace-management-ui.json"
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
            name       = "prod_us_workplace-management-ui"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "prod-us-workplace-management-ui-us-east4-neg"

serverless_negs = {
  "prod-us-workplace-management-ui-us-east4-neg" = {
    cloud_run_services = ["workplace-management-ui"]
  },
}
