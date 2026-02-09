/******************************************
  Details of export-controller Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
region                           = "us-east4"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-export-controller-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "export-controller",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  export-controller = {
    service_account_name = "export-controller"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_export-controller",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_export-controller",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "projects/828407182283/secrets/staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-exports-staging",
    role   = "roles/storage.objectViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "insights_exports_pending_queue_staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

cloud_run = {
  "export-controller" = {
    service_name                  = "dev-export-controller-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "export-controller"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-controller@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "export-controller"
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
        name = "staging_aws_export-controller"
        secret = {
          secret = "staging_aws_export-controller"
          items = {
            path    = "staging_aws_export-controller.json"
            version = "2"
          }
        }
      },
      {
        name = "staging_export-controller"
        secret = {
          secret = "staging_export-controller"
          items = {
            path    = "staging_export-controller.json"
            version = "36"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-controller-gar/export-controller:staging6"
        container_name  = "export-controller"
        ports = {
          container_port = 7644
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
            name       = "staging_aws_export-controller"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_export-controller"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 7644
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
            port         = 7644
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

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "insights_exports_pending_queue_staging" = {
    # service_project_id = "rbn-development"
    topic_name = "insights_exports_pending_queue_staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "pending-exports-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "insights_exports_pending_dlq"
        maximum_backoff              = "60s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "insights_exports_pending_dlq" = {
    topic_name = "insights_exports_pending_dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "pending-exports-dlq-subscription"
      }
    ]
  }
}

labels = {
  environment = "dev"
}
