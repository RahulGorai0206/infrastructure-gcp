service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-graphql-hive-router-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "graphql-hive-router",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  graphql-hive-router = {
    service_account_name = "graphql-hive-router"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_graphql-hive-router",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_graphql-hive-router",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


# ----------------------------------------------------
# CloudRun ---
# ----------------------------------------------------

cloud_run = {
  "graphql-hive-router" = {
    service_name                  = "dev-graphql-hive-router-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-hive-router"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-hive-router@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "graphql-hive-router"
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
        name = "staging_aws_graphql-hive-router"
        secret = {
          secret = "staging_aws_graphql-hive-router"
          items = {
            path    = "staging_aws_graphql-hive-router.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_graphql-hive-router"
        secret = {
          secret = "staging_graphql-hive-router"
          items = {
            path    = "staging_graphql-hive-router.json"
            version = "23"
          }
        }
      },
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-hive-router-gar/graphql-hive-router:master-caaf68c98"
        container_name  = "graphql-hive-router"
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
            name       = "staging_aws_graphql-hive-router"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_graphql-hive-router"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/health"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/health"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 2
      max_instance_count = 4
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-graphql-hive-router-us-east4-neg"

serverless_negs = {
  "dev-graphql-hive-router-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-graphql-hive-router-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-graphql-hive-router-cert"
domain_names = [
  "hive-router.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "graphql-hive-router"
# domain               = "hive-router.rahuldev.co"
# certificate_map_name = "dev-graphql-hive-router-cert-map"
# backend_config = {
#   neg_name = "dev-graphql-hive-router-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["hive-router.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "graphql-hive-router"
certificate_map_name = "dev-graphql-hive-router-cert-map"
backend_services = {
  "graphql-hive-router" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-graphql-hive-router-us-east4-neg"
  },
}
default_backend_key = "graphql-hive-router"
routing_rules = [
  {
    hostnames           = ["hive-router.rahuldev.co"]
    default_backend_key = "graphql-hive-router"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "graphql-hive-router"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------

int_certificates = {
  "dev-us-east4-graphql-hive-router-int-cert" = {
    domain_name = "hive-router-internal.rahuldev.co"
    # description = "Certificate for the internal domain"
  },
}
# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-us-east4-graphql-hive-router-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-us-east4-graphql-hive-router" = {
    serverless_neg_name = "dev-graphql-hive-router-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["hive-router-internal.rahuldev.co"]
    path_matcher = "dev-us-east4-graphql-hive-router-pm"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-us-east4-graphql-hive-router"
      },
      # {
      #   paths = ["", ""]
      #   redirect = {
      #     path_redirect = ""
      #   }
      # }
    ]
  },
]
labels = {
  environment = "dev"
}
