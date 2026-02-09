/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-action-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "action-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  action-service = {
    service_account_name = "action-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_action-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_action-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "action-service" = {
    service_name                  = "dev-action-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "action-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "action-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "action-service"
    }
    volumes = [
      {
        name = "staging_aws_action-service"
        secret = { secret = "staging_aws_action-service",
        items = { path = "staging_aws_action-service.json", version = "1" } }
      },
      {
        name = "staging_action-service"
        secret = { secret = "staging_action-service",
        items = { path = "staging_action-service.json", version = "10" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-action-service-gar/rahul-action-service@sha256:5d8253f69c5dc1856e685e0098e3e7ea85479fa9a0a6b2f72821eaea40559d59"
        container_name  = "rahul-action-service"
        ports = {
          container_port = 8690
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_aws_action-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_action-service"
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
            path         = "/_statusz"
            port         = 8690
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
            port         = 8690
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

# project_id = "rbn-develepment"
region   = "us-east4"
neg-name = "dev-action-service-us-east4-neg"

serverless_negs = {
  "action-service-us-east4" = {                             # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-action-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-action-service-cert"
domain_names = [
  "actions.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "action-service"
certificate_map_name = "dev-action-service-cert-map"
backend_services = {
  "action-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-action-service-us-east4-neg"
  },
}
default_backend_key = "action-service"
routing_rules = [
  {
    hostnames            = ["actions.rahuldev.co"]
    default_backend_key  = "action-service"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ------------------------------------------------------------------
# Secret Manager configurations
# ------------------------------------------------------------------

secret_manager = {
  staging_action-service_dashboard-url = {
    id = "staging_action-service_dashboard-url"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_action-service_slack-signing-token = {
    id = "staging_action-service_slack-signing-token"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_action-service_slack-verification-token = {
    id = "staging_action-service_slack-verification-token"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_action-service_rahul-app-token = {
    id = "staging_action-service_rahul-app-token"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
}