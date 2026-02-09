/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-graphql-federation-user-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "graphql-federation-user",
      region      = "us-east4"
    }
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "user-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}


service_account_configs = {
  graphql-federation-user = {
    service_account_name = "graphql-federation-user"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-user",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-user",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-user_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "graphql-federation-user" = {
    service_name                  = "dev-graphql-federation-user-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-federation-user"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-federation-user@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "graphql-federation-user"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_federation-user"
        secret = {
          secret = "staging_aws_federation-user"
          items = {
            path    = "staging_aws_federation-user.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_federation-user"
        secret = {
          secret = "staging_federation-user"
          items = {
            path    = "staging_federation-user.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_federation-user_mysql-rw"
        secret = {
          secret = "staging_federation-user_mysql-rw"
          items = {
            path    = "staging_federation-user_mysql-rw.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-user-gar/rahul-graphql-user:staging"
        container_name  = "graphql-federation-user"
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
            name       = "staging_aws_federation-user"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-user"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_federation-user_mysql-rw"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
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
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-graphql-federation-user-us-east4-neg"

serverless_negs = {
  "dev-graphql-federation-user-us-east4-neg" = {
    cloud_run_services = ["dev-graphql-federation-user-us-east4-cr"]
  },
}

pubsub_config = {
  "user-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "user-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name = "reservation-events-staging-subscription"
      }
    ]
  }
}
