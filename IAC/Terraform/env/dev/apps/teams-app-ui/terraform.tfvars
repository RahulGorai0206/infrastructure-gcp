service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "teams-app-ui"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "teams-app-ui",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  teams-app-ui = {
    service_account_name = "teams-app-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_teams-app-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_teams-app-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "teams-app-ui" = {
    service_name                  = "dev-teams-app-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "teams-app-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "teams-app-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "teams-app-ui"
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
        name = "staging_aws_teams-app-ui"
        secret = { secret = "staging_aws_teams-app-ui",
        items = { path = "staging_aws_teams-app-ui.json", version = "1" } }
      },
      {
        name = "staging_teams-app-ui"
        secret = { secret = "staging_teams-app-ui",
        items = { path = "staging_teams-app-ui.json", version = "10" } }
      }
    ]
    containers = [
      {
        container_name  = "teams-app-ui"
        container_image = "us-east4-docker.pkg.dev/rbn-development/teams-app-ui/teams-app-ui:staging-1"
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
          { name       = "staging_aws_teams-app-ui",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "staging_teams-app-ui",
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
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
    max_instance_request_concurrency = "1000"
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
neg-name = "dev-teams-app-ui-us-east4-neg"

serverless_negs = {
  "dev-teams-app-ui-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-teams-app-ui-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id = "rahul-management"

location = "global"
managed_certificates = {
  "dev-teams-app-ui-cert" = {
    domain_name = "teams-app-ui.rahuldev.co"
    description = "Certificate for the teams-app-ui"
  },
  "dev-teams-app-cert" = {
    domain_name = "teams-app.rahuldev.co"
    description = "Certificate for the teams-app"
  }

}


# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "teams-app-ui"
# certificate_map_name = "dev-teams-app-cert-map"
# backend_config = {
#   neg_name = "dev-teams-app-ui-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["teams-app-ui.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   },
#   {
#     hostnames = ["teams-app.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "teams-app-ui"
certificate_map_name = "dev-teams-app-cert-map"
backend_services = {
  "teams-app-ui" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-teams-app-ui-us-east4-neg"
  },
}
default_backend_key = "teams-app-ui"
routing_rules = [
  {
    hostnames            = ["teams-app-ui.rahuldev.co"]
    default_backend_key  = "teams-app-ui"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  },
  {
    hostnames            = ["teams-app.rahuldev.co"]
    default_backend_key  = "teams-app-ui"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
