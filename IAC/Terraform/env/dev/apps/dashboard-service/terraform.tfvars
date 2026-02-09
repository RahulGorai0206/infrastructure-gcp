service_project_id = "rbn-development"
# cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
# cloudflare_zone_id               = "blank"

# pubsub_config = {
#   "map-upload-events-staging" = {
#     service_project_id = "rbn-development"
#     topic_name = "map-upload-events-staging"
#     topic_labels = {
#       env    = "dev"
#       region = "us-east4"
#     }
#   }
# }

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-dashboard-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "dashboard-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  dashboard-service = {
    service_account_name = "dashboard-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_dashboard-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_dashboard-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }

}
bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-insights-ui-staging",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-schedule-ui-staging",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_03" = {
    bucket = "gcp-rahul-visits-ui-staging",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_04" = {
    bucket = "gcp-rahul-setup-ui-staging",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_05" = {
    bucket = "gcp-dashboard-shell-bucket",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_06" = {
    bucket = "gcp-staging-workplace-dashboard",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_07" = {
    bucket = "gcp-rahul-floor-plan-manager-ui-staging",
    role   = "roles/storage.bucketViewer"
  }
}

cloud_run = {
  "dashboard-service" = {
    service_name                  = "dev-dashboard-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "dashboard-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "dashboard-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "dashboard-service"
    }
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_dashboard-service"
        secret = { secret = "staging_aws_dashboard-service",
        items = { path = "staging_aws_dashboard-service.json", version = "1" } }
      },
      {
        name = "staging_dashboard-service"
        secret = { secret = "staging_dashboard-service",
        items = { path = "staging_dashboard-service.json", version = "20" } }
      }
    ]
    containers = [
      {
        container_image = "http://us-east4-docker.pkg.dev/rbn-development/dev-us-east4-dashboard-service-gar/dashboard-service:master-5149b491ce"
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
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }


        volume_mounts = [
          { name = "staging_aws_dashboard-service",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_dashboard-service",
          mount_path = "/etc/env-secrets.d/20_secrets" }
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-dashboard-service-us-east4-neg"

serverless_negs = {
  "dev-dashboard-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-dashboard-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  dashboard-shell-bucket = {
    app_name           = "gcp-dashboard-shell-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "dashboard-shell-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  },
}
