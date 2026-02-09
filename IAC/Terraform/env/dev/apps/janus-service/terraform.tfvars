/******************************************
  Details of Janus-Service Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-janus-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "janus-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  janus-service = {
    service_account_name = "janus-service"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_janus-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_janus-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Janus-Service Cloud Run
 *****************************************/

cloud_run = {
  "janus-service" = {
    service_name                  = "dev-janus-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "janus-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "janus-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "janus-service"
    }
    volumes = [
      {
        name = "staging_aws_janus-service"
        secret = {
          secret = "staging_aws_janus-service"
          items = {
            path    = "staging_aws_janus-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_janus-service"
        secret = {
          secret = "staging_janus-service"
          items = {
            path    = "staging_janus-service.json"
            version = "16"
          }
        }
      }
    ]
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-janus-service-gar/janus-service"
        container_name  = "janus-service"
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
            name       = "staging_aws_janus-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_janus-service"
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
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-janus-service-us-east4-neg"

serverless_negs = {
  "dev-janus-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-janus-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-janus-service-cert"
domain_names = [
  "janus-service.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "janus-service"
# domain               = "janus-service.rahuldev.co"
# certificate_map_name = "dev-janus-service-cert-map"
# backend_config = {
#   neg_name = "dev-janus-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["janus-service.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

prefix               = "dev"
name                 = "janus-service"
certificate_map_name = "dev-janus-service-cert-map"
backend_services = {
  "janus-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-janus-service-us-east4-neg"
  },
}
default_backend_key = "janus-service"
routing_rules = [
  {
    hostnames           = ["janus-service.rahuldev.co"]
    default_backend_key = "janus-service"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "janus-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
