service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-badge-presence-collector-web-gar = {
    repo_name   = "dev-us-east4-badge-presence-collector-web-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "badge-presence-collector-web",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  badge-presence-collector-web = {
    service_account_name = "badge-presence-collector-web"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}
secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-badge-presence-collector-us-east4-staging",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-badge-presence-collector-us-east4-staging",
    role   = "roles/storage.bucketViewer"
  }
}

cloud_run = {
  "badge-presence-collector-web" = {
    service_name                  = "dev-badge-presence-collector-web-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "badge-presence-collector-web"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "badge-presence-collector-web@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "badge-presence-collector-web"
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
        name = "staging_aws_badge-presence-collector-web"
        secret = {
          secret = "staging_aws_badge-presence-collector-web"
          items = {
            path    = "staging_aws_badge-presence-collector-web.json"
            version = "2"
          }
        }
      },
      {
        name = "staging_badge-presence-collector-web"
        secret = {
          secret = "staging_badge-presence-collector-web"
          items = {
            path    = "staging_badge-presence-collector-web.json"
            version = "15"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-web-gar/badge-presence-collector-web:staging"
        container_name  = "rahul-badge-presence-collector-web"
        ports = {
          container_port = 4000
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
            name       = "staging_aws_badge-presence-collector-web"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_badge-presence-collector-web"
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
            port         = 4000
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
            port         = 4000
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 4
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
#   staging_badge-presence-collector-web = {
#     id = "staging_badge-presence-collector-web"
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
neg_name = "dev-badge-presence-collector-web-us-east4-neg"

serverless_negs = {
  "dev-badge-presence-collector-web-us-east4-neg" = {
    cloud_run_services = ["dev-badge-presence-collector-web-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-badge-presence-collector-web-us-east4-int-cert" = {
    domain_name = "badge-presence-collector-internal.rahuldev.co"
    description = "Certificate for the badge-presence-collector-web internal domain"
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
certificate_name = "dev-badge-presence-collector-web-cert"
domain_names = [
  "badge-presence-collector.rahuldev.co",
]
location = "global"

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-badge-presence-collector-web-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-badge-presence-collector-web-us-east4" = {
    serverless_neg_name = "dev-badge-presence-collector-web-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["badge-presence-collector-internal.rahuldev.co"]
    path_matcher = "dev-badge-presence-collector-web-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-badge-presence-collector-web-us-east4"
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
name                 = "badge-presence-collector-web"
certificate_map_name = "dev-badge-presence-collector-web-cert-map"
backend_services = {
  "badge-presence-collector-web" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-badge-presence-collector-web-us-east4-neg"
  },
}
default_backend_key = "badge-presence-collector-web"
routing_rules = [
  {
    hostnames            = ["badge-presence-collector.rahuldev.co"]
    default_backend_key  = "badge-presence-collector-web"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
