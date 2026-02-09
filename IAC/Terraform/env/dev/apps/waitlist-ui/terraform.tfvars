service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-waitlist-ui-gar = {
    repo_name   = "dev-us-east4-waitlist-ui-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "waitlist-ui",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  waitlist-ui = {
    service_account_name = "waitlist-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_waitlist-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_waitlist-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "waitlist-ui" = {
    service_name                  = "dev-waitlist-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "waitlist-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "waitlist-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "waitlist-ui"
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
        name = "staging_aws_waitlist-ui"
        secret = {
          secret = "staging_aws_waitlist-ui"
          items = {
            path    = "staging_aws_waitlist-ui.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_waitlist-ui"
        secret = {
          secret = "staging_waitlist-ui"
          items = {
            path    = "staging_waitlist-ui.json"
            version = "8"
          }
        }
      }
    ]
    containers = [
      {
        container_name  = "waitlist-ui"
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-waitlist-ui-gar/waitlist-ui:dev"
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
            name       = "staging_aws_waitlist-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_waitlist-ui"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 20
          period_seconds        = 20
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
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
neg-name = "dev-waitlist-ui-us-east4-neg"

serverless_negs = {
  "dev-waitlist-ui-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-waitlist-ui-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-waitlist-ui-cert"
domain_names = [
  "waitlist.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "waitlist-ui"
# domain               = "waitlist.rahuldev.co"
# certificate_map_name = "dev-waitlist-ui-cert-map"
# backend_config = {
#   neg_name = "dev-waitlist-ui-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["waitlist.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "waitlist-ui"
certificate_map_name = "dev-waitlist-ui-cert-map"
backend_services = {
  "waitlist-ui" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-waitlist-ui-us-east4-neg"
  },
}
default_backend_key = "waitlist-ui"
routing_rules = [
  {
    hostnames           = ["waitlist.rahuldev.co"]
    default_backend_key = "waitlist-ui"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "waitlist-ui"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
