host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

region           = "us-east4"
certificate_name = "dev-graphql-federation-device-int-cert"
domain_names     = ["device.rahuldev.co"]

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-graphql-federation-device-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "graphql-federation-device",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  graphql-federation-device = {
    service_account_name = "graphql-federation-device"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_graphql-federation-device",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_graphql-federation-device",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "graphql-federation-device" = {
    service_name                  = "dev-graphql-federation-device-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-federation-device"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-federation-device@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "graphql-federation-device"
    }
    volumes = [
      {
        name = "staging_aws_graphql-federation-device"
        secret = {
          secret = "staging_aws_graphql-federation-device"
          items = {
            path    = "staging_aws_graphql-federation-device.json"
            version = "4"
          }
        }
      },
      {
        name = "staging_graphql-federation-device"
        secret = {
          secret = "staging_graphql-federation-device"
          items = {
            path    = "staging_graphql-federation-device.json"
            version = "16"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-device-gar/rahul-graphql-device:master-caaf68c98"
        container_name  = "graphql-federation-device"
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
            name       = "staging_aws_graphql-federation-device"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_graphql-federation-device"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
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
      max_instance_count = 4
    }
  }
}


# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------
neg-name = "dev-graphql-federation-device-us-east4-neg"

serverless_negs = {
  "dev-graphql-federation-device-us-east4-neg" = {
    cloud_run_services = ["dev-graphql-federation-device-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
