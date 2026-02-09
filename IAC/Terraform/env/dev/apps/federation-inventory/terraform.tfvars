host_project_id                  = "rahul-management"
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-inventory-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-inventory",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-inventory = {
    service_account_name = "federation-inventory"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-inventory",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-inventory",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-inventory" = {
    service_name                  = "dev-federation-inventory-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-inventory"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-inventory@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-inventory"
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
        name = "staging_aws_federation-inventory"
        secret = {
          secret = "staging_aws_federation-inventory"
          items = {
            path    = "staging_aws_federation-inventory.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-inventory"
        secret = {
          secret = "staging_federation-inventory"
          items = {
            path    = "staging_federation-inventory.json"
            version = "19"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-inventory-gar/rahul-graphql-inventory:dev"
        container_name  = "federation-inventory"
        ports = {
          container_port = 9733
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        # Corrected indentation for the blocks below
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
            name       = "staging_aws_federation-inventory"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-inventory"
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
            port         = 9733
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
            port         = 9733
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
neg-name = "dev-federation-inventory-us-east4-neg"

serverless_negs = {
  "federation-inventory-us-east4-neg" = {                         # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-federation-inventory-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
certificate_name = "dev-federation-inventory-cert"
domain_names = [
  "federation-inventory.rahuldev.co",
]
location = "global"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "federation-inventory"
certificate_map_name = "dev-federation-inventory-cert-map"
backend_services = {
  "federation-inventory" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-federation-inventory-us-east4-neg"
  },
}
default_backend_key = "federation-inventory"
routing_rules = [
  {
    hostnames           = ["federation-inventory.rahuldev.co"]
    default_backend_key = "federation-inventory"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "federation-inventory"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
