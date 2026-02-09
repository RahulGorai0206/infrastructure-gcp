service_project_id = "rahul-production-us"

/******************************************
  Details of Artifact Repository
 *****************************************/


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
    bucket = "retention-entity-fetcher-results-bucket-prod-us-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "retention-entity-fetcher-results-bucket-prod-us-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "retention-entity-fetcher-results-queue-production-topic-us-east4"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "pubsub-subscriber" = {
      subscription_name = "retention-entity-fetcher-results-queue-prod-us-subscription-us-east4"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_retention-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_retention-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_retention-entity-deleter_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "retention-entity-deleter" = {
    service_name                  = "prod-us-retention-entity-deleter-us-east4-cr"
    datadog_service_name          = "retention-entity-deleter"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "retention-entity-deleter@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "retention-entity-deleter"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_retention-entity-deleter"
        secret = { secret = "prod_aws_retention-entity-deleter",
        items = { path = "prod_aws_retention-entity-deleter.json", version = "latest" } }
      },
      {
        name = "prod_us_retention-entity-deleter"
        secret = { secret = "prod_us_retention-entity-deleter",
        items = { path = "prod_us_retention-entity-deleter.json", version = "latest" } }
      },
      {
        name = "prod_us_retention-entity-deleter_mysql-rw"
        secret = { secret = "prod_us_retention-entity-deleter_mysql-rw",
        items = { path = "staging_retention-entity-deleter_mysql-rw.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_name  = "retention-entity-deleter"
        container_image = "us-east4-docker.pkg.dev/rbn-development/retention-entity-deleter/retention-entity-deleter:production-2"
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
            memory = "1Gi"
          }
        }

        volume_mounts = [
          { name       = "prod_aws_retention-entity-deleter",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "prod_us_retention-entity-deleter",
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          { name       = "prod_us_retention-entity-deleter_mysql-rw",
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}
