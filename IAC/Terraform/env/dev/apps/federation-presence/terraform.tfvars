host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-presence-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-presence",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-presence = {
    service_account_name = "federation-presence"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "user-presence-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-presence",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-presence",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-presence" = {
    service_name                  = "dev-federation-presence-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-presence"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-presence@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-presence"
    }
    volumes = [
      {
        name = "staging_aws_federation-presence"
        secret = {
          secret = "staging_aws_federation-presence"
          items = {
            path    = "staging_aws_federation-presence.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-presence"
        secret = {
          secret = "staging_federation-presence"
          items = {
            path    = "staging_federation-presence.json"
            version = "16"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-presence-gar/federation-presence:dev"
        container_name  = "federation-presence"
        ports = {
          container_port = 9744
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
            name       = "staging_aws_federation-presence"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-presence"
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
            port         = 9744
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
            port         = 9744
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
neg-name = "dev-federation-presence-us-east4-neg"

serverless_negs = {
  "dev-federation-presence-us-east4-neg" = {
    cloud_run_services = ["dev-federation-presence-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}


pubsub_config = {
  "user-presence-staging" = {
    topic_name = "user-presence-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
}
