service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Artifact Registry
repo = {
  dev-us-east4-rooms-service-gar = {
    repo_name   = "dev-us-east4-rooms-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "rooms-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  rooms-service = {
    service_account_name = "rooms-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_rooms-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_rooms-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_rooms-service_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "rooms-service" = {
    service_name                  = "dev-rooms-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "rooms-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "rooms-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "rooms-service"
    }
    volumes = [
      {
        name = "staging_aws_rooms-service"
        secret = {
          secret = "staging_aws_rooms-service"
          items = {
            path    = "staging_aws_rooms-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_rooms-service"
        secret = {
          secret = "staging_rooms-service"
          items = {
            path    = "staging_rooms-service.json"
            version = "10"
          }
        }
      },
      {
        name = "staging_rooms-service_mysql-ro"
        secret = {
          secret = "staging_rooms-service_mysql-ro"
          items = {
            path    = "staging_rooms-service_mysql-ro.json"
            version = "5"
          }
        }
      }
    ]
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-rooms-service-gar/rahul-rooms-services:master-2b01fa4"
        container_name  = "rooms-service"
        ports = {
          container_port = 4888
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
            name       = "staging_aws_rooms-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_rooms-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_rooms-service_mysql-ro"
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
            port         = 4888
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
            port         = 4888
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-rooms-service-us-east4-neg"

serverless_negs = {
  "dev-rooms-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-rooms-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-rooms-services-cert"
domain_names = [
  "rooms-services.rahuldev.co",
]
location = "global"

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "rooms-services"
certificate_map_name = "dev-rooms-services-cert-map"
backend_services = {
  "rooms-services" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-rooms-service-us-east4-neg"
  },
}
default_backend_key = "rooms-services"
routing_rules = [
  {
    hostnames           = ["rooms-services.rahuldev.co"]
    default_backend_key = "rooms-services"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
