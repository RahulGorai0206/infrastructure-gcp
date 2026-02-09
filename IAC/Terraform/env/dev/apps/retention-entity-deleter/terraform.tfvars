service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "retention-entity-deleter"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "retention-entity-deleter",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  retention-entity-deleter = {
    service_account_name = "retention-entity-deleter"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-retention-entity-fetcher-results-bucket-staging-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-retention-entity-fetcher-results-bucket-staging-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "retention-entity-fetcher-results-queue-staging-topic-us-east4"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "pubsub-subscriber" = {
      subscription_name = "retention-entity-fetcher-results-queue-staging-subscription-us-east4"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_retention-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_retention-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_retention-entity-deleter_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "retention-entity-deleter" = {
    service_name                  = "dev-retention-entity-deleter-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "retention-entity-deleter"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "retention-entity-deleter@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "retention-entity-deleter"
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
        name = "staging_aws_retention-entity-deleter"
        secret = { secret = "staging_aws_retention-entity-deleter",
        items = { path = "staging_aws_retention-entity-deleter.json", version = "latest" } }
      },
      {
        name = "staging_retention-entity-deleter"
        secret = { secret = "staging_retention-entity-deleter",
        items = { path = "staging_retention-entity-deleter.json", version = "latest" } }
      },
      {
        name = "staging_retention-entity-deleter_mysql-rw"
        secret = { secret = "staging_retention-entity-deleter_mysql-rw",
        items = { path = "staging_retention-entity-deleter_mysql-rw.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_name  = "retention-entity-deleter"
        container_image = "us-east4-docker.pkg.dev/rbn-development/retention-entity-deleter/retention-entity-deleter:staging-2"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

        volume_mounts = [
          { name       = "staging_aws_retention-entity-deleter",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "staging_retention-entity-deleter",
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          { name       = "staging_retention-entity-deleter_mysql-rw",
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
            port         = 8080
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
            port         = 8080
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
