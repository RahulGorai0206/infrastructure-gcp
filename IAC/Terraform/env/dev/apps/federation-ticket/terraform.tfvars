host_project_id                  = "rahul-management"
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-ticket-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-ticket",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-ticket = {
    service_account_name = "federation-ticket"
  }
}


bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-tickets-us-east4-staging",
    role   = "roles/storage.objectUser"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-ticket",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-ticket",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-ticket_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# CloudRun ---
# ----------------------------------------------------

cloud_run = {
  "federation-ticket" = {
    service_name                  = "dev-federation-ticket-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-ticket"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-ticket@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-ticket"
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
        name = "staging_aws_federation-ticket"
        secret = {
          secret = "staging_aws_federation-ticket"
          items = {
            path    = "staging_aws_federation-ticket.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-ticket"
        secret = {
          secret = "staging_federation-ticket"
          items = {
            path    = "staging_federation-ticket.json"
            version = "18"
          }
        }
      },
      {
        name = "staging_federation-ticket_mysql-ro"
        secret = {
          secret = "staging_federation-ticket_mysql-ro"
          items = {
            path    = "staging_federation-ticket_mysql-ro.json"
            version = "11"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-ticket-gar/rahul-graphql-ticket:dev"
        container_name  = "federation-ticket"
        ports = {
          container_port = 9745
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
            name       = "staging_aws_federation-ticket"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-ticket"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_federation-ticket_mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 9745
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9745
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
neg-name = "dev-federation-ticket-us-east4-neg"

serverless_negs = {
  "dev-federation-ticket-us-east4-neg" = {
    cloud_run_services = ["dev-federation-ticket-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
