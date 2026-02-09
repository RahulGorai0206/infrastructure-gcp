service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "map-upload-events-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "map-upload-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  map-upload-service = {
    repo_name   = "dev-us-east4-map-upload-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "map-upload-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  map-upload-service = {
    service_account_name = "map-upload-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_map-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_map-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "map-upload-events-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

cloud_run = {
  "map-upload-service" = {
    service_name                  = "dev-map-upload-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "map-upload-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "map-upload-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "map-upload-service"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_map-upload-service"
        secret = {
          secret = "staging_aws_map-upload-service"
          items = {
            path    = "staging_aws_map-upload-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_map-upload-service"
        secret = {
          secret = "staging_map-upload-service"
          items = {
            path    = "staging_map-upload-service.json"
            version = "15"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-map-upload-service-gar/map-upload-service:1.0.0"
        container_name  = "map-upload-service"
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
            name       = "staging_aws_map-upload-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_map-upload-service"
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
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-map-upload-service-us-east4-neg"

serverless_negs = {
  "dev-map-upload-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-map-upload-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-map-upload-service-cert"
domain_names = [
  "maps.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "map-upload-service"
# domain               = "maps.rahuldev.co"
# certificate_map_name = "dev-map-upload-service-cert-map"
# backend_config = {
#   neg_name = "dev-map-upload-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["maps.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]


prefix               = "dev"
name                 = "map-upload-service"
certificate_map_name = "dev-map-upload-service-cert-map"
backend_services = {
  "map-upload-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-map-upload-service-us-east4-neg"
  },
}
default_backend_key = "map-upload-service"
routing_rules = [
  {
    hostnames           = ["maps.rahuldev.co"]
    default_backend_key = "map-upload-service"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "map-upload-service""
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
