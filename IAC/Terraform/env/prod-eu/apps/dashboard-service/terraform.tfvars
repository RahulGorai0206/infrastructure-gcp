host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  dashboard-service = {
    service_account_name = "dashboard-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_dashboard-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_dashboard-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }

}
bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-dashboard-bucket-production-eu",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-schedule-ui-production-eu-west3",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_03" = {
    bucket = "gcp-rahul-visits-ui-eu-west3-production",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_04" = {
    bucket = "gcp-rahul-insights-ui-production-eu-west3",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_05" = {
    bucket = "gcp-rahul-setup-ui-production-eu-west3",
    role   = "roles/storage.bucketViewer"
  }
  "bucket_iam_member_06" = {
    bucket = "gcp-production-workplace-dashboard-eu",
    role   = "roles/storage.bucketViewer"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "dashboard-service" = {
    service_name                  = "dashboard-service"
    datadog_service_name          = "dashboard-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "dashboard-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "dashboard-service"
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
        name = "prod_aws_dashboard-service"
        secret = {
          secret = "prod_aws_dashboard-service"
          items = {
            path    = "prod_aws_dashboard-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_dashboard-service"
        secret = {
          secret = "prod_eu_dashboard-service"
          items = {
            path    = "prod_eu_dashboard-service.json"
            version = "15"
          }
        }
      },
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-dashboard-service-gar/dashboard-service:production"
        container_name  = "dashboard-service"
        ports = {
          container_port = 4836
          name           = "http1"
        }
        container_args = ["node", "app.js"]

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
            name       = "prod_aws_dashboard-service",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_dashboard-service",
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
            port         = 4836
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 100
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 4836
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
neg-name = "prod-eu-dashboard-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-dashboard-service-eu-west3-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dashboard-service"] # supply respective cloud run services
  },
}
