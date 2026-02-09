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
  assistant-service = {
    repo_name   = "dev-us-east4-assistant-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "assistant-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  assistant-service = {
    service_account_name = "assistant-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_assistant-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_assistant-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "assistant-service" = {
    service_name                  = "dev-assistant-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "assistant-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "assistant-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "assistant-service"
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
        name = "staging_aws_assistant-service"
        secret = {
          secret = "staging_aws_assistant-service"
          items = {
            path    = "staging_aws_assistant-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_assistant-service"
        secret = {
          secret = "staging_assistant-service"
          items = {
            path    = "staging_assistant-service.json"
            version = "10"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-assistant-service-gar/assistant-service"
        container_name  = "assistant-service"
        ports = {
          container_port = 8091
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_aws_assistant-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_assistant-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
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
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8091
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
            port         = 8091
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
neg-name = "dev-assistant-service-us-east4-neg"

serverless_negs = {
  "dev-assistant-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-assistant-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-assistant-service-cert"
domain_names = [
  "assistant.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "assistant-service"
# domain               = "assistant.rahuldev.co"
# certificate_map_name = "dev-assistant-service-cert-map"
# backend_config = {
#   neg_name = "dev-assistant-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["assistant.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "assistant-service"
certificate_map_name = "dev-assistant-service-cert-map"
backend_services = {
  "assistant-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-assistant-service-us-east4-neg"
  },
}
default_backend_key = "assistant-service"
routing_rules = [
  {
    hostnames           = ["assistant.rahuldev.co"]
    default_backend_key = "assistant-service"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
