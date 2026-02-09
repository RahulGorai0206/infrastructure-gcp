/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-mobile-map-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "mobile-map",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  mobile-map-service = {
    service_account_name = "mobile-map-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_mobile-map",
    role        = "roles/secretmanager.secretAccessor"
  },
}

cloud_run = {
  "mobile-map-service" = {
    service_name                  = "dev-mobile-map-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "mobile-map-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "mobile-map-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "mobile-map-service"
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
        name = "staging_mobile-map"
        secret = {
          secret = "staging_mobile-map"
          items = {
            path    = "staging_mobile-map.json"
            version = "latest"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-mobile-map-gar/mobile-map:dev"
        container_name  = "mobile-map-service"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        volume_mounts = [
          {
            name       = "staging_mobile-map"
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
            path         = "/statusz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 10
          period_seconds        = 10
          failure_threshold     = 5
          http_get = {
            path         = "/healthz"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

# project_id = "rbn-develepment"
region   = "us-east4"
neg-name = "dev-mobile-map-service-us-east4-neg"

serverless_negs = {
  "dev-mobile-map-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-mobile-map-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-mobile-map-service-cert"
domain_names = [
  "mobile-map.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "mobile-map-service"
certificate_map_name = "dev-mobile-map-service-cert-map"
backend_services = {
  "mobile-map-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-mobile-map-service-us-east4-neg"
  },
}
default_backend_key = "mobile-map-service"
routing_rules = [
  {
    hostnames            = ["mobile-map.rahuldev.co"]
    default_backend_key  = "mobile-map-service"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
