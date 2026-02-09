service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Artifact Registry
repo = {
  dev-us-east4-workplace-management-ui-gar = {
    repo_name   = "dev-us-east4-workplace-management-ui-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "workplace-management-ui",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  workplace-management-ui = {
    service_account_name = "workplace-management-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_workplace-management-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_workplace-management-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "workplace-management-ui" = {
    service_name                  = "dev-workplace-management-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "workplace-management-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "workplace-management-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "workplace-management-ui"
    }
    volumes = [
      {
        name = "staging_aws_workplace-management-ui"
        secret = {
          secret = "staging_aws_workplace-management-ui"
          items = {
            path    = "staging_aws_workplace-management-ui.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_workplace-management-ui"
        secret = {
          secret = "staging_workplace-management-ui"
          items = {
            path    = "staging_workplace-management-ui.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-workplace-management-ui-gar/workplace-management-ui:dev"
        container_name  = "workplace-management-ui"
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
            name       = "staging_aws_workplace-management-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_workplace-management-ui"
            mount_path = "/etc/env-secrets.d/20_secrets"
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
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-workplace-management-ui-us-east4-neg"

serverless_negs = {
  "dev-workplace-management-ui-us-east4-neg" = {
    cloud_run_services = ["dev-workplace-management-ui-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-wm-ui-cert"
domain_names = [
  "workplace-management-ui.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "workplace-management-ui"
certificate_map_name = "dev-workplace-management-ui-cert-map"
backend_services = {
  "workplace-management-ui" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-workplace-management-ui-us-east4-neg"
  },
}
default_backend_key = "workplace-management-ui"
routing_rules = [
  {
    hostnames            = ["workplace-management-ui.rahuldev.co"]
    default_backend_key  = "workplace-management-ui"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
