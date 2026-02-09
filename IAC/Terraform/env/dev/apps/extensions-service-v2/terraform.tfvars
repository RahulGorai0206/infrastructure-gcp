service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  extensions-service = {
    repo_name   = "dev-us-east4-extensions-service-v2-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "extensions-service-v2",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  extensions-service-v2 = {
    service_account_name = "extensions-service-v2"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_extensions-service-v2",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_extensions-service-v2",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "extensions-service-v2" = {
    service_name                  = "dev-extensions-service-v2-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "extensions-service-v2"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "extensions-service-v2@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "extensions-service-v2"
    }
    volumes = [
      {
        name = "staging_aws_extensions-service-v2"
        secret = {
          secret = "staging_aws_extensions-service-v2"
          items = {
            path    = "staging_aws_extensions-service-v2.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_extensions-service-v2"
        secret = {
          secret = "staging_extensions-service-v2"
          items = {
            path    = "staging_extensions-service-v2.json"
            version = "11"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-extensions-service-v2-gar/extensions-service-v2:dev"
        container_name  = "extensions-service-v2"
        ports = {
          container_port = 3020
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
            name       = "staging_aws_extensions-service-v2"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_extensions-service-v2"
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
            port         = 3020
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
            port         = 3020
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
neg-name = "dev-extensions-service-v2-us-east4-neg"

serverless_negs = {
  "dev-extensions-service-v2-us-east4-neg" = {
    # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-extensions-service-v2-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-extensions-service-v2-cert"
domain_names = [
  "extensions-v2.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "extensions-service-v2"
# domain               = "extensions-v2.rahuldev.co"
# certificate_map_name = "dev-extensions-service-v2-cert-map"
# backend_config = {
#   neg_name = "dev-extensions-service-v2-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["extensions-v2.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "extensions-service-v2"
certificate_map_name = "dev-extensions-service-v2-cert-map"
backend_services = {
  "extensions-service-v2" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-extensions-service-v2-us-east4-neg"
  },
}
default_backend_key = "extensions-service-v2"
routing_rules = [
  {
    hostnames           = ["extensions-v2.rahuldev.co"]
    default_backend_key = "extensions-service-v2"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "extensions-service-v2"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
