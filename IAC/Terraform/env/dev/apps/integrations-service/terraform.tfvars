/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-integrations-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "integrations-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  integrations-service = {
    service_account_name = "integrations-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_integrations-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_integrations-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_integrations-service_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "integrations-service" = {
    service_name                  = "dev-integrations-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "integrations-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "integrations-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "integrations-service"
    }
    volumes = [
      {
        name = "staging_aws_integrations-service"
        secret = {
          secret = "staging_aws_integrations-service"
          items = {
            path    = "staging_aws_integrations-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_integrations-service"
        secret = {
          secret = "staging_integrations-service"
          items = {
            path    = "staging_integrations-service.json"
            version = "11"
          }
        }
      },
      {
        name = "staging_integrations-service_mysql-rw"
        secret = {
          secret = "staging_integrations-service_mysql-rw"
          items = {
            path    = "staging_integrations-service_mysql-rw.json"
            version = "8"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-integrations-service-gar/integrations-service:1.0.0"
        container_name  = "integrations-service"
        ports = {
          container_port = 3131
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
            name       = "staging_aws_integrations-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_integrations-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_integrations-service_mysql-rw"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 3131
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 3131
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
neg-name = "dev-integrations-service-us-east4-neg"

serverless_negs = {
  "dev-integrations-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-integrations-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-integrations-service-cert"
domain_names = [
  "integrations-service.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "integrations-service"
# domain               = "integrations-service.rahuldev.co"
# certificate_map_name = "dev-integrations-service-cert-map"
# backend_config = {
#   neg_name = "dev-integrations-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["integrations-service.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

prefix               = "dev"
name                 = "integrations-service"
certificate_map_name = "dev-integrations-service-cert-map"
backend_services = {
  "integrations-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-integrations-service-us-east4-neg"
  },
}
default_backend_key = "integrations-service"
routing_rules = [
  {
    hostnames           = ["integrations-service.rahuldev.co"]
    default_backend_key = "integrations-service"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "integrations-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
