/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-mcp-server-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "mcp-server",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  mcp-server = {
    service_account_name = "mcp-server"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_mcp-server",
    role        = "roles/secretmanager.secretAccessor"
  },
}

cloud_run = {
  "mcp-server" = {
    service_name                  = "dev-mcp-server-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "mcp-server"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "mcp-server@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "mcp-server"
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
        name = "staging_mcp-server"
        secret = {
          secret = "staging_mcp-server"
          items = {
            path    = "mcp-server.json"
            version = "latest"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-mcp-server-gar/mcp-server:dev"
        container_name  = "mcp-server"
        ports = {
          container_port = 3000
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        volume_mounts = [
          {
            name       = "staging_mcp-server"
            mount_path = "/etc/env-secrets.d/01_secrets"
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
            port         = 3000
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 10
          period_seconds        = 10
          failure_threshold     = 5
          http_get = {
            path         = "/_healthz"
            port         = 3000
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 10
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-mcp-server-us-east4-neg"

serverless_negs = {
  "dev-mcp-server-us-east4-neg" = {
    cloud_run_services = ["dev-mcp-server-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-mcp-server-cert"
domain_names = [
  "mcp.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "mcp-server"
certificate_map_name = "dev-mcp-server-cert-map"
backend_services = {
  "mcp-server" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-mcp-server-us-east4-neg"
  },
}
default_backend_key = "mcp-server"
routing_rules = [
  {
    hostnames            = ["mcp.rahuldev.co"]
    default_backend_key  = "mcp-server"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
