/******************************************
  Details of EXPORT GENERATOR Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
region                           = "us-east4"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-export-generator-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "export-generator",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  export-generator = {
    service_account_name = "export-generator"
    project_level_roles  = ["roles/pubsub.viewer"]
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-exports-staging",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-exports-staging",
    role   = "roles/storage.bucketViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "insights_exports_pending_queue_staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "rahul_email_queue_staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "pending-exports-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "rahul-email-pubsub-subscription-staging"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_export-generator",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_export-generator",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  export-generator = {
    app_name           = "export-bucket-gcp"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "export-bucket-gcp"
      region      = "us-east4"
    }
    retention_policy = null
  }
}

cloud_run = {
  "export-generator" = {
    service_name                  = "dev-export-generator-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "export-generator"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-generator@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "export-generator"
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
        name = "staging_aws_export-generator"
        secret = {
          secret = "staging_aws_export-generator"
          items = {
            path    = "staging_aws_export-generator.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_export-generator"
        secret = {
          secret = "staging_export-generator"
          items = {
            path    = "staging_export-generator.json"
            version = "12"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-generator-gar/export-generator:dev"
        container_name  = "export-generator"
        ports = {
          container_port = 11587
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        volume_mounts = [
          {
            name       = "staging_aws_export-generator"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_export-generator"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]


        resources = {
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }


        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 11587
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
            port         = 11587
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "rahul_email_queue_staging" = {
    service_project_id = "rbn-development"
    topic_name         = "rahul_email_queue_staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

labels = {
  environment = "dev"
}
