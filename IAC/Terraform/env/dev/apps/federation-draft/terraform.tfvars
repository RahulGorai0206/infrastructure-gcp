service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  federation-draft = {
    repo_name   = "dev-us-east4-federation-draft-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-draft",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-draft = {
    service_account_name = "federation-draft"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "draft-event-listener-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}


pubsub_config = {
  "draft-staging" = {
    topic_name   = "draft-staging"
    create_topic = true
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "draft-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "draft-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "federation-draft@rbn-development.iam.gserviceaccount.com"
      }
    ]
  },
  "draft-staging-dlq" = {
    topic_name   = "draft-staging-dlq"
    create_topic = true
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "draft-staging-dlq-subscription"
        service_account = "federation-draft@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-draft_postgres-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_federation-draft_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-draft" = {
    service_name                  = "dev-federation-draft-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-draft"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-draft@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-draft"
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
        name = "staging_aws_federation-draft"
        secret = {
          secret = "staging_aws_federation-draft"
          items = {
            path    = "staging_aws_federation-draft.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-draft_postgres-ro"
        secret = {
          secret = "staging_federation-draft_postgres-ro"
          items = {
            path    = "staging_federation-draft_postgres-ro.json"
            version = "7"
          }
        }
      },
      {
        name = "staging_federation-draft"
        secret = {
          secret = "staging_federation-draft"
          items = {
            path    = "staging_federation-draft.json"
            version = "23"
          }
        }
      },
      {
        name = "staging_federation-draft_mysql-ro"
        secret = {
          secret = "staging_federation-draft_mysql-ro"
          items = {
            path    = "staging_federation-draft_mysql-ro.json"
            version = "9"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-draft-gar/federation-draft:dev"
        container_name  = "federation-draft"
        ports = {
          container_port = 9747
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
            name       = "staging_aws_federation-draft"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-draft_postgres-ro"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_federation-draft"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
          {
            name       = "staging_federation-draft_mysql-ro"
            mount_path = "/etc/env-secrets.d/40_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 9747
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
            port         = 9747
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
neg_name = "dev-federation-draft-us-east4-neg"

serverless_negs = {
  "dev-federation-draft-us-east4-neg" = {
    cloud_run_services = ["dev-federation-draft-us-east4-cr"]
  },
}

host_project_id = "rahul-management"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
