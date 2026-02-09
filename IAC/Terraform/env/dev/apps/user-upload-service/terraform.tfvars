service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Artifact Registry
repo = {
  dev-us-east4-user-upload-service-gar = {
    repo_name   = "dev-us-east4-user-upload-service-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "user-upload-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  user-upload-service = {
    service_account_name = "user-upload-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_user-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_user-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging-user-upload-service-cron-job",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "user-upload-service" = {
    service_name                  = "dev-user-upload-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "user-upload-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "user-upload-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "user-upload-service"
    }

    volumes = [
      {
        name = "staging_aws_user-upload-service"
        secret = {
          secret = "staging_aws_user-upload-service"
          items = {
            path    = "staging_aws_user-upload-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_user-upload-service"
        secret = {
          secret = "staging_user-upload-service"
          items = {
            path    = "staging_user-upload-service.json"
            version = "13"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-upload-service-gar/user-upload-service:dev"
        container_name  = "user-upload-service"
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
            name       = "staging_aws_user-upload-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_user-upload-service"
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
          timeout_seconds       = 5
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-user-upload-service-us-east4-neg"

serverless_negs = {
  "dev-user-upload-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-user-upload-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-user-upload-service-cert"
domain_names = [
  "user-upload.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "user-upload-service"
# domain               = "user-upload.rahuldev.co"
# certificate_map_name = "dev-user-upload-service-cert-map"
# backend_config = {
#   neg_name = "dev-user-upload-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["user-upload.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   },
# ]

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "user-upload-service"
certificate_map_name = "dev-user-upload-service-cert-map"
backend_services = {
  "user-upload-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-user-upload-service-us-east4-neg"
  },
}
default_backend_key = "user-upload-service"
routing_rules = [
  {
    hostnames           = ["user-upload.rahuldev.co"]
    default_backend_key = "user-upload-service"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "user-upload-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
