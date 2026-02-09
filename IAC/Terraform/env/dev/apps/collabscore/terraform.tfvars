# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-collabscore-gar = {
    repo_name   = "dev-us-east4-collabscore-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "collabscore",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  collabscore = {
    service_account_name = "collabscore"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_collabscore",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_collabscore",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "collabscore" = {
    service_name                  = "dev-collabscore-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "collabscore"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "collabscore@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "collabscore"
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
        name = "staging_aws_collabscore"
        secret = { secret = "staging_aws_collabscore",
        items = { path = "staging_aws_collabscore.json", version = "2" } }
      },
      {
        name = "staging_collabscore"
        secret = { secret = "staging_collabscore",
        items = { path = "staging_collabscore.json", version = "15" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-collabscore-gar/collabscore:latest"
        container_name  = "rahul-collabscore"
        ports = {
          container_port = 3000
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
          { name = "staging_aws_collabscore",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_collabscore",
          mount_path = "/etc/env-secrets.d/09_secrets" }

        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 3000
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
            port         = 3000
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
neg-name = "dev-collabscore-us-east4-neg"

serverless_negs = {
  "dev-collabscore-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-collabscore-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-collabscore-cert"
domain_names = [
  "collabscore.rahuldev.co",
]
location = "global"

collabscore_certs = {
  "dev-collabscore-com-cert" = {
    domain_name = "dev.collabscore.com"
    description = "Certificate for the dev.collabscore.com domain"
  },
  "dev-clbsr-com-cert" = {
    domain_name = "dev.clbsr.com"
    description = "Certificate for dev.clbsr.com domain"
  },
}

prefix               = "dev"
name                 = "collabscore"
certificate_map_name = "dev-collabscore-cert-map"
backend_services = {
  "collabscore" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-collabscore-us-east4-neg"
  },
}
default_backend_key = "collabscore"
routing_rules = [
  {
    hostnames            = ["collabscore.rahuldev.co", "dev.collabscore.com", "dev.clbsr.com"]
    default_backend_key  = "collabscore"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
