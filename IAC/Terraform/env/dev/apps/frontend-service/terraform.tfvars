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
  frontend-service = {
    repo_name   = "dev-us-east4-frontend-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "frontend-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  frontend-service = {
    service_account_name = "frontend-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_frontend-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_frontend-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "frontend-service" = {
    service_name                  = "dev-frontend-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "frontend-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "frontend-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "frontend-service"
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
        name = "staging_aws_frontend-service"
        secret = {
          secret = "staging_aws_frontend-service"
          items = {
            path    = "staging_aws_frontend-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_frontend-service"
        secret = {
          secret = "staging_frontend-service"
          items = {
            path    = "staging_frontend-service.json"
            version = "14"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-frontend-service-gar/frontend-service:master-5e675cb-20250926T195552Z"
        container_name  = "frontend-service"
        ports = {
          container_port = 8097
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
            name       = "staging_aws_frontend-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_frontend-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 8097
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
            port         = 8097
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-frontend-service-us-east4-neg"

serverless_negs = {
  "dev-frontend-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-frontend-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-frontend-service-cert"
domain_names = [
  "frontend-service.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "frontend-service"
# domain               = "frontend-service.rahuldev.co"
# certificate_map_name = "dev-frontend-service-cert-map"
# backend_config = {
#   neg_name = "dev-frontend-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["frontend-service.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "frontend-service"
certificate_map_name = "dev-frontend-service-cert-map"
backend_services = {
  "frontend-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-frontend-service-us-east4-neg"
  },
}
default_backend_key = "frontend-service"
routing_rules = [
  {
    hostnames           = ["frontend-service.rahuldev.co"]
    default_backend_key = "frontend-service"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "frontend-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
