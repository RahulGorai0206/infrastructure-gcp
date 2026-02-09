/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-hive-composition-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-hive-composition",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-hive-composition = {
    service_account_name = "federation-hive-composition"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_graphql-federation-hive-composition",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_graphql-federation-hive-composition",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-hive-composition" = {
    service_name                  = "dev-federation-hive-composition-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-hive-composition"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-hive-composition@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-hive-composition"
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
        name = "staging_aws_graphql-federation-hive-composition"
        secret = {
          secret = "staging_aws_graphql-federation-hive-composition"
          items = {
            path    = "staging_aws_graphql-federation-hive-composition.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_graphql-federation-hive-composition"
        secret = {
          secret = "staging_graphql-federation-hive-composition"
          items = {
            path    = "staging_graphql-federation-hive-composition.json"
            version = "9"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-hive-composition-gar/federation-hive-composition:dev"
        container_name  = "federation-hive-composition"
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
            name       = "staging_aws_graphql-federation-hive-composition"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_graphql-federation-hive-composition"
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
neg-name = "dev-federation-hive-composition-us-east4-neg"

serverless_negs = {
  "dev-federation-hive-composition-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-federation-hive-composition-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
certificate_name = "dev-federation-hive-composition-cert"
domain_names = [
  "hive-composition.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "federation-hive-composition"
# domain               = "hive-composition.rahuldev.co"
# certificate_map_name = "dev-federation-hive-composition-cert-map"
# backend_config = {
#   neg_name = "dev-federation-hive-composition-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["hive-composition.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "federation-hive-composition"
certificate_map_name = "dev-federation-hive-composition-cert-map"
backend_services = {
  "federation-hive-composition" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-federation-hive-composition-us-east4-neg"
  },
}
default_backend_key = "federation-hive-composition"
routing_rules = [
  {
    hostnames           = ["hive-composition.rahuldev.co"]
    default_backend_key = "federation-hive-composition"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "federation-hive-composition"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
