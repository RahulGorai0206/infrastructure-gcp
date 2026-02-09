service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-janus-ui-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "janus-ui",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  janus-ui = {
    service_account_name = "janus-ui"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_janus-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_janus-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Janus-Ui Cloud Run
 *****************************************/


cloud_run = {
  "janus-ui" = {
    service_name                  = "dev-janus-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "janus-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "janus-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "janus-ui"
    }
    volumes = [
      {
        name = "staging_aws_janus-ui"
        secret = {
          secret = "staging_aws_janus-ui"
          items = {
            path    = "staging_aws_janus-ui.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_janus-ui"
        secret = {
          secret = "staging_janus-ui"
          items = {
            path    = "staging_janus-ui.json"
            version = "10"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-janus-ui-gar/janus-ui:staging4"
        container_name  = "janus-ui"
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
            name       = "staging_aws_janus-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_janus-ui"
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
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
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

region   = "us-east4"
neg-name = "dev-janus-ui-us-east4-neg"

serverless_negs = {
  "dev-janus-ui-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-janus-ui-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-janus-ui-cert"
domain_names = [
  "janus.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "janus-ui"
certificate_map_name = "dev-janus-ui-cert-map"
backend_services = {
  "janus-ui" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-janus-ui-us-east4-neg"
    iap = {
      enabled              = true
      oauth2_client_id     = "dev_oauth2_client_id"
      oauth2_client_secret = "dev_oauth2_secret_id"
    }
  },
}
default_backend_key = "janus-ui"
routing_rules = [
  {
    hostnames           = ["janus.rahuldev.co"]
    default_backend_key = "janus-ui"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "janus-ui"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ------------------------------------------------------------------
# OAuth - IAP configurations
# ------------------------------------------------------------------

iap_authorized_groups = [
  "janusstaging@rahul.com", "sysops@rahul.com"
]
iap_backend_service_name = "dev-janus-ui-backend-service"

# ------------------------------------------------------------------
# Secret manager configs
# ------------------------------------------------------------------

secret_manager = {
  secret_manager_01 = {
    id = "dev_oauth2_client_id"
    labels = {
      env    = "dev",
      region = "us-east4"
    }
  },
  secret_manager_02 = {
    id = "dev_oauth2_secret_id"
    labels = {
      env    = "dev",
      region = "us-east4"
    }
  },
}
