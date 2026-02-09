service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  ai-rahul-agent = {
    repo_name   = "dev-us-east4-ai-agent-rahul-agent-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "ai-rahul-agent",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  ai-rahul-agent = {
    service_account_name    = "ai-rahul-agent"
    custom_role_id          = "ai_rahul_agent_role"
    custom_role_permissions = ["storage.objects.get", "storage.objects.list"]
    project_level_roles     = ["roles/secretmanager.secretAccessor", "roles/storage.objectUser", "roles/aiplatform.user", "projects/rbn-development/roles/ai_rahul_agent_role"]
  }
}

cloud_run = {
  "ai-rahul-agent" = {
    service_name                  = "ai-rahul-agent"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "ai-rahul-agent"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "ai-rahul-agent@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    invoker_iam_disabled          = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "ai-rahul-agent"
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
        name = "staging_rahul-agent-base"
        secret = {
          secret = "staging_rahul-agent-base"
          items = {
            path    = "staging_rahul-agent-base.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_rahul-agent-rahul"
        secret = {
          secret = "staging_rahul-agent-rahul"
          items = {
            path    = "staging_rahul-agent-rahul.json"
            version = "latest"
          }
        }
      }
    ]
    startup_probe = {
      initial_delay_seconds = 0
      timeout_seconds       = 1
      period_seconds        = 1
      failure_threshold     = 120
      http_get = {
        path         = "/_healthz"
        port         = 8000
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
        port         = 8000
        http_headers = []
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-ai-agent-rahul-agent-gar/rahul-agent:staging"
        container_name  = "ai-rahul-agent"
        ports = {
          container_port = 8000
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_rahul-agent-base"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
          {
            name       = "staging_rahul-agent-rahul"
            mount_path = "/etc/env-secrets.d/40_secrets"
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
      }
    ]
    max_instance_request_concurrency = "100"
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
neg_name = "dev-ai-rahul-agent-us-east4-neg"

serverless_negs = {
  "dev-ai-rahul-agent-us-east4-neg" = {
    cloud_run_services = ["ai-rahul-agent"]
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-ai-rahul-agent-cert"
domain_names = [
  "ai-rahul-agent.rahuldev.co",
]
location = "global"

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "ai-rahul-agent"
certificate_map_name = "dev-ai-rahul-agent-cert-map"
backend_services = {
  "ai-rahul-agent" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-ai-rahul-agent-us-east4-neg"
  },
}
default_backend_key = "ai-rahul-agent"
routing_rules = [
  {
    hostnames            = ["ai-rahul-agent.rahuldev.co"]
    default_backend_key  = "ai-rahul-agent"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
