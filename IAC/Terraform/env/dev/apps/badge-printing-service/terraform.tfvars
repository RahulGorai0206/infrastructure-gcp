# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-badge-printing-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "badge-printing-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  badge-printing-service = {
    service_account_name = "badge-printing-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_badge-printing-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_badge-printing-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "badge-printing-service" = {
    service_name                  = "dev-badge-printing-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "badge-printing-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "badge-printing-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "badge-printing-service"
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
        name = "staging_aws_badge-printing-service"
        secret = {
          secret = "staging_aws_badge-printing-service"
          items = {
            path    = "staging_aws_badge-printing-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_badge-printing-service"
        secret = {
          secret = "staging_badge-printing-service"
          items = {
            path    = "staging_badge-printing-service.json"
            version = "13"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-printing-service-gar/badge-printing-service:prod-main-b8b215d"
        container_name  = "rahul-badge-printing-service"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_aws_badge-printing-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_badge-printing-service"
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
            path         = "/_healthz"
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Secret Manager configurations
# ------------------------------------------------------------------

secret_manager = {
  staging_env_provider = {
    id = "staging_env_provider"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  staging_badge-printing-service = {
    id = "staging_badge-printing-service"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-badge-printing-service-us-east4-neg"

serverless_negs = {
  "dev-badge-printing-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-badge-printing-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-badge-printing-service-cert"
domain_names = [
  "badges.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "badge-printing-service"
# domain               = "badges.rahuldev.co"
# certificate_map_name = "dev-badge-printing-service-cert-map"
# backend_config = {
#   neg_name = "dev-badge-printing-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["badges.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "badge-printing-service"
certificate_map_name = "dev-badge-printing-service-cert-map"
backend_services = {
  "badge-printing-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-badge-printing-service-us-east4-neg"
  },
}
default_backend_key = "badge-printing-service"
routing_rules = [
  {
    hostnames           = ["badges.rahuldev.co"]
    default_backend_key = "badge-printing-service"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "badge-printing-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
