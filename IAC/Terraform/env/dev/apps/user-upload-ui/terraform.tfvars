service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Artifact Registry
repo = {
  dev-us-east4-user-upload-ui-gar = {
    repo_name   = "dev-us-east4-user-upload-ui-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "user-upload-ui",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  user-upload-ui = {
    service_account_name = "user-upload-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_user-upload-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_user-upload-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "user-upload-ui" = {
    service_name                  = "dev-user-upload-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "user-upload-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "user-upload-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "user-upload-ui"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_user-upload-ui"
        secret = {
          secret = "staging_aws_user-upload-ui"
          items = {
            path    = "staging_aws_user-upload-ui.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_user-upload-ui"
        secret = {
          secret = "staging_user-upload-ui"
          items = {
            path    = "staging_user-upload-ui.json"
            version = "8"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-ui-gar/user-upload-ui:dev"
        container_name  = "user-upload-ui"
        ports = {
          container_port = 8080
          name           = "http1"
        }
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
          {
            name       = "staging_aws_user-upload-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_user-upload-ui"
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
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region          = "us-east4"
neg-name        = "dev-user-upload-ui-us-east4-neg"
host_project_id = "rahul-management"

serverless_negs = {
  "dev-user-upload-ui-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-user-upload-ui-us-east4-cr"] # supply respective cloud run services
  },
}
