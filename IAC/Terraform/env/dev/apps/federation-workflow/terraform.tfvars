host_project_id                  = "rahul-management"
region                           = "us-east4"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# certificate_name = "dev-federation-workflow-int-cert"
# domain_names     = ["workflow.rahuldev.co"]

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-workflow-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-workflow",
      region      = "us-east4"
    }
  }
}



# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------



pubsub_config = {
  "workflow-events-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "workflow-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}


service_account_configs = {
  federation-workflow = {
    service_account_name = "federation-workflow"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-workflow",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-workflow",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-workflow" = {
    service_name                  = "dev-federation-workflow-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-workflow"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-workflow@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-workflow"
    }
    volumes = [
      {
        name = "staging_aws_federation-workflow"
        secret = {
          secret = "staging_aws_federation-workflow"
          items = {
            path    = "staging_aws_federation-workflow.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-workflow"
        secret = {
          secret = "staging_federation-workflow"
          items = {
            path    = "staging_federation-workflow.json"
            version = "13"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-workflow-gar/federation-workflow:master-caaf68c98"
        container_name  = "federation-workflow"
        ports = {
          container_port = 9733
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
            name       = "staging_aws_federation-workflow"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-workflow"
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
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 60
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
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------
neg-name = "dev-federation-workflow-us-east4-neg"

serverless_negs = {
  "dev-federation-workflow-us-east4-neg" = {
    cloud_run_services = ["dev-federation-workflow-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
