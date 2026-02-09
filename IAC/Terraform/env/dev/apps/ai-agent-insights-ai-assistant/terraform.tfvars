service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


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
  ai-agent-insights-ai-assistant = {
    repo_name   = "dev-us-east4-ai-agent-insights-ai-assistant-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "ai-agent-insights-ai-assistant",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  ai-agent-insights-ai-assistant = {
    service_account_name    = "ai-agent-insights-ai-assistant"
    custom_role_id          = "ai_agent_insights_ai_assistant_role"
    custom_role_permissions = ["storage.objects.get", "storage.objects.list"]
    project_level_roles     = ["roles/secretmanager.secretAccessor", "roles/storage.objectUser", "roles/aiplatform.user", "projects/rbn-development/roles/ai_agent_insights_ai_assistant_role"]
  }
}

cloud_run = {
  "ai-agent-insights-ai-assistant" = {
    service_name                  = "ai-insights-ai-assistant"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "ai-agent-insights-ai-assistant"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "ai-agent-insights-ai-assistant@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    invoker_iam_disabled          = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "ai-agent-insights-ai-assistant"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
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
        name = "staging_aws_rahul-agent-base"
        secret = {
          secret = "staging_aws_rahul-agent-base"
          items = {
            path    = "staging_aws_rahul-agent-base.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_rahul-agent-insights-ai-assistant"
        secret = {
          secret = "staging_rahul-agent-insights-ai-assistant"
          items = {
            path    = "staging_rahul-agent-insights-ai-assistant.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_aws_rahul-agent-insights-ai-assistant"
        secret = {
          secret = "staging_aws_rahul-agent-insights-ai-assistant"
          items = {
            path    = "staging_aws_rahul-agent-insights-ai-assistant.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-ai-agent-insights-ai-assistant-gar/insights-ai-assistant:staging"
        container_name  = "ai-agent-insights-ai-assistant"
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
            name       = "staging_aws_rahul-agent-base"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_rahul-agent-insights-ai-assistant"
            mount_path = "/etc/env-secrets.d/40_secrets"
          },
          {
            name       = "staging_aws_rahul-agent-insights-ai-assistant"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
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
neg_name = "dev-ai-agent-insights-ai-assistant-us-east4-neg"

serverless_negs = {
  "dev-ai-agent-insights-ai-assistant-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["ai-insights-ai-assistant"]   # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-ai-agent-insights-ai-assistant-cert"
domain_names = [
  "ai-agent-insights-ai-assistant.rahuldev.co",
]
location = "global"



/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix                        = "dev"
name                          = "ai-agent-insights-ai-assistant"
certificate_map_name          = "dev-ai-agent-insights-ai-assistant-cert-map"
enable_http_to_https_redirect = false
backend_services = {
  "ai-agent-insights-ai-assistant" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-ai-agent-insights-ai-assistant-us-east4-neg"
  },
}
default_backend_key = "ai-agent-insights-ai-assistant"
routing_rules = [
  {
    hostnames            = ["ai-agent-insights-ai-assistant.rahuldev.co"]
    default_backend_key  = "ai-agent-insights-ai-assistant"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
