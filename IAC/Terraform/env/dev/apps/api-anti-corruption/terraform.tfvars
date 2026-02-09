service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-api-anti-corruption-gar = {
    repo_name   = "dev-us-east4-api-anti-corruption-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "api-anti-corruption",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  api-anti-corruption = {
    service_account_name = "api-anti-corruption"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_api-anti-corruption",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_api-anti-corruption",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_anti-corruption_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_anti-corruption_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "api-anti-corruption" = {
    service_name                  = "dev-api-anti-corruption-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "api-anti-corruption"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "api-anti-corruption@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "api-anti-corruption"
    }
    volumes = [
      {
        name = "staging_aws_api-anti-corruption"
        secret = {
          secret = "staging_aws_api-anti-corruption"
          items = {
            path    = "staging_aws_api-anti-corruption.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_api-anti-corruption"
        secret = {
          secret = "staging_api-anti-corruption"
          items = {
            path    = "staging_api-anti-corruption.json"
            version = "8"
          }
        }
      },
      {
        name = "staging_anti-corruption_mysql-ro"
        secret = {
          secret = "staging_anti-corruption_mysql-ro"
          items = {
            path    = "staging_anti-corruption_mysql-ro.json"
            version = "8"
          }
        }
      },
      {
        name = "staging_anti-corruption_mysql-rw"
        secret = {
          secret = "staging_anti-corruption_mysql-rw"
          items = {
            path    = "staging_anti-corruption_mysql-rw.json"
            version = "6"
          }
        }
      }
    ]
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-api-anti-corruption-gar/api-anti-corruption:main-62b762e"
        container_name  = "api-anti-corruption"
        ports = {
          container_port = 9733
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_aws_api-anti-corruption"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_api-anti-corruption"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_anti-corruption_mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
          {
            name       = "staging_anti-corruption_mysql-rw"
            mount_path = "/etc/env-secrets.d/40_secrets"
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
neg-name = "dev-api-anti-corruption-us-east4-neg"

serverless_negs = {
  "dev-api-anti-corruption-us-east4-neg" = {
    cloud_run_services = ["dev-api-anti-corruption-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-api-anti-corruption-us-east4-int-cert" = {
    domain_name = "acl.rahuldev.co"
    description = "Certificate for the api-anti-corruption internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-api-anti-corruption-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-api-anti-corruption-us-east4" = {
    serverless_neg_name = "dev-api-anti-corruption-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["acl.rahuldev.co"]
    path_matcher = "dev-api-anti-corruption-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-api-anti-corruption-us-east4"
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
