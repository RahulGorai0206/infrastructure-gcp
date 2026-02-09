host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-retention-policy-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "proxysql",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  retention-policy-service = {
    service_account_name = "retention-policy-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_retention-policy-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_retention-policy-service",
    role        = "roles/secretmanager.secretAccessor"
  },

  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "retention-policy-service" = {
    service_name                  = "dev-retention-policy-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "retention-policy-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "retention-policy-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "retention-policy-service"
    }
    volumes = [
      {
        name = "staging_aws_retention-policy-service"
        secret = {
          secret = "staging_aws_retention-policy-service"
          items = {
            path    = "staging_aws_retention-policy-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_retention-policy-service"
        secret = {
          secret = "staging_retention-policy-service"
          items = {
            path    = "staging_retention-policy-service.json"
            version = "12"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-retention-policy-service-gar/retention-policy-service:1.0.0"
        container_name  = "retention-policy-service"
        ports = {
          container_port = 11432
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
            name       = "staging_aws_retention-policy-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_retention-policy-service"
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
            port         = 11432
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 11432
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
neg-name = "dev-retention-policy-service-us-east4-neg"

serverless_negs = {
  "dev-retention-policy-service-us-east4-neg" = {
    cloud_run_services = ["dev-retention-policy-service-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

