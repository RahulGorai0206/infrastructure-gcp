# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


service_account_configs = {
  collabscore = {
    service_account_name = "collabscore"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_collabscore",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_collabscore",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "collabscore" = {
    service_name                  = "prod-us-collabscore-us-east4-cr"
    datadog_service_name          = "collabscore"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "collabscore@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "collabscore"
    }
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_collabscore"
        secret = { secret = "prod_aws_collabscore",
        items = { path = "prod_aws_collabscore.json", version = "latest" } }
      },
      {
        name = "prod_us_collabscore"
        secret = { secret = "prod_us_collabscore",
        items = { path = "prod_us_collabscore.json", version = "latest" } }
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
          cpu_idle = false
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        volume_mounts = [
          { name = "prod_aws_collabscore",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "prod_us_collabscore",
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}


# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "prod-us-collabscore-us-east4-neg"

serverless_negs = {
  "prod-us-collabscore-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["prod-us-collabscore-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "prod-us-collabscore-cert"
domain_names = [
  "collabscore.rahul.com",
]
location = "global"

collabscore_certs = {
  # "prod-us-collabscore-com-cert" = {
  #   domain_name = "collabscore.com"
  #   description = "Certificate for the collabscore.com domain"
  # },
  # "prod-us-clbsr-com-cert" = {
  #   domain_name = "clbsr.com"
  #   description = "Certificate for clbsr.com domain"
  # },
}

prefix               = "prod-us"
ext_lb_name          = "collabscore"
certificate_map_name = "prod-us-collabscore-cert-map"
backend_services = {
  "collabscore" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "prod-us-collabscore-us-east4-neg"
  },
}
default_backend_key = "collabscore"
routing_rules = [
  {
    hostnames = [
      "collabscore.rahul.com",
      # "collabscore.com",
      # "clbsr.com"
    ]
    default_backend_key  = "collabscore"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
