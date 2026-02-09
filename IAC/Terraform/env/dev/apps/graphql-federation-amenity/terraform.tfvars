host_project_id                  = "rahul-management"
region                           = "us-east4"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-graphql-federation-amenity-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "graphql-federation-amenity",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  graphql-federation-amenity = {
    service_account_name = "graphql-federation-amenity"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-amenity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-amenity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-amenity_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "graphql-federation-amenity" = {
    service_name                  = "dev-graphql-federation-amenity-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-federation-amenity"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-federation-amenity@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "graphql-federation-amenity"
    }
    volumes = [
      {
        name = "staging_aws_federation-amenity"
        secret = {
          secret = "staging_aws_federation-amenity"
          items = {
            path    = "staging_aws_federation-amenity.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-amenity"
        secret = {
          secret = "staging_federation-amenity"
          items = {
            path    = "staging_federation-amenity.json"
            version = "14"
          }
        }
      },
      {
        name = "staging_federation-amenity_mysql-ro"
        secret = {
          secret = "staging_federation-amenity_mysql-ro"
          items = {
            path    = "staging_federation-amenity_mysql-ro.json"
            version = "7"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-amenity-gar/rahul-graphql-amenity:master-caaf68c98"
        container_name  = "graphql-federation-amenity"
        ports = {
          container_port = 9741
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
            name       = "staging_aws_federation-amenity"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-amenity"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_federation-amenity_mysql-ro"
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
            port         = 9741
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
            port         = 9741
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
neg-name = "dev-graphql-federation-amenity-us-east4-neg"

serverless_negs = {
  "dev-graphql-federation-amenity-us-east4-neg" = {
    cloud_run_services = ["dev-graphql-federation-amenity-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
