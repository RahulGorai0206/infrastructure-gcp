/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


service_account_configs = {
  mcp-server = {
    service_account_name = "mcp-server"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_mcp-server",
    role        = "roles/secretmanager.secretAccessor"
  },
}

cloud_run = {
  "mcp-server" = {
    service_name                  = "prod-us-mcp-server-us-east4-cr"
    datadog_service_name          = "mcp-server"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "mcp-server@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "mcp-server"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }

    volumes = [
      {
        name = "prod_us_mcp-server"
        secret = {
          secret = "prod_us_mcp-server"
          items = {
            path    = "mcp-server.json"
            version = "latest"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-mcp-server-gar/mcp-server:production"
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
            name       = "prod_us_mcp-server"
            mount_path = "/etc/env-secrets.d/01_secrets"
          }
        ]

        resources = {
          cpu_idle          = false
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 10
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "prod-us-mcp-server-us-east4-neg"

serverless_negs = {
  "prod-us-mcp-server-us-east4-neg" = {
    cloud_run_services = ["prod-us-mcp-server-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "prod-us-mcp-server-cert"
domain_names = [
  "mcp.prod-us.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "prod-us"
ext_lb_name          = "mcp-server"
certificate_map_name = "prod-us-mcp-server-cert-map"
backend_services = {
  "mcp-server" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "prod-us-mcp-server-us-east4-neg"
  },
}
default_backend_key = "mcp-server"
routing_rules = [
  {
    hostnames            = ["mcp.prod-us.rahuldev.co"]
    default_backend_key  = "mcp-server"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
