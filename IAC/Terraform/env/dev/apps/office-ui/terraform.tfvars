service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# Artifact Registry
repo = {
  dev-us-east4-office-ui-gar = {
    repo_name   = "dev-us-east4-office-ui-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "office-ui",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  office-ui = {
    service_account_name = "office-ui"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_office-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_office-ui",
    role        = "roles/secretmanager.secretAccessor"
  },

  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/


cloud_run = {
  "office-ui" = {
    service_name                  = "dev-office-ui-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "office-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "office-ui@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "office-ui"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    },
    volumes = [
      {
        name = "staging_aws_office-ui"
        secret = {
          secret = "staging_aws_office-ui"
          items = {
            path    = "staging_aws_office-ui.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_office-ui"
        secret = {
          secret = "staging_office-ui"
          items = {
            path    = "staging_office-ui.json"
            version = "9"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-office-ui-gar/office-ui@sha256:89e622c45d26c287dee1f063bce9f5e85ec9578feeb6bd2bf90a900b7d29d5aa"
        container_name  = "office-ui"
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
            name       = "staging_aws_office-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_office-ui"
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
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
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
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region          = "us-east4"
neg-name        = "dev-office-ui-us-east4-neg"
host_project_id = "rahul-management"

serverless_negs = {
  "dev-office-ui-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-office-ui-us-east4-cr"] # supply respective cloud run services
  },
}
