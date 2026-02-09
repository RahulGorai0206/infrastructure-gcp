service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-feature-flag-service-gar = {
    repo_name   = "dev-us-east4-feature-flag-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "feature-flag-service",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  feature-flag-service = {
    service_account_name = "feature-flag-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_feature-flag-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_feature-flag-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "feature-flag-service" = {
    service_name                  = "dev-feature-flag-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "feature-flag-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "feature-flag-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "feature-flag-service"
    }
    volumes = [
      {
        name = "staging_aws_feature-flag-service"
        secret = {
          secret = "staging_aws_feature-flag-service"
          items = {
            path    = "staging_aws_feature-flag-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_feature-flag-service"
        secret = {
          secret = "staging_feature-flag-service"
          items = {
            path    = "staging_feature-flag-service.json"
            version = "15"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-feature-flag-service-gar/feature-flag-service:dev"
        container_name  = "feature-flag-service"
        ports = {
          container_port = 4242
          name           = "http1"
        }
        container_command = null
        container_args    = null

        volume_mounts = [
          {
            name       = "staging_aws_feature-flag-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_feature-flag-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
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
            path         = "/_statusz"
            port         = 4242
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
            port         = 4242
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
# Secret Manager configurations
# ------------------------------------------------------------------

# secret_manager = {
#   staging_env_provider = {
#     id = "staging_env_provider"
#     labels = {
#       env    = "dev"
#       region = "us-east4"
#     }
#   },
#   staging_feature-flag-service = {
#     id = "staging_feature-flag-service"
#     labels = {
#       env    = "dev"
#       region = "us-east4"
#     }
#   },
# }

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-feature-flag-service-us-east4-neg"

serverless_negs = {
  "dev-feature-flag-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-feature-flag-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-feature-flag-service-cert"
domain_names = [
  "feature-flags.rahuldev.co",
]
location = "global"

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------

int_certificates = {
  "dev-us-east4-feature-flag-service-int-cert" = {
    domain_name = "feature-flags-internal.rahuldev.co"
    # description = "Certificate for the internal domain"
  },
}
# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-us-east4-feature-flag-service-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-us-east4-feature-flag-service" = {
    serverless_neg_name = "dev-feature-flag-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["feature-flags-internal.rahuldev.co"]
    path_matcher = "dev-us-east4-feature-flag-service-int-pm"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-us-east4-feature-flag-service"
      },
    ]
  },
]
labels = {
  environment = "dev"
}

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "feature-flag-service"
certificate_map_name = "dev-feature-flag-service-cert-map"
backend_services = {
  "feature-flag-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-feature-flag-service-us-east4-neg"
  },
}
default_backend_key = "feature-flag-service"
routing_rules = [
  {
    hostnames           = ["feature-flags.rahuldev.co"]
    default_backend_key = "feature-flag-service"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "feature-flag-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
