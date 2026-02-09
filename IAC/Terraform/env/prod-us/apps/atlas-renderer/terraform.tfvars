/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rahul-production-us"


/******************************************
  Details of Service Account
 *****************************************/

service_account_configs = {
  atlas-renderer = {
    service_account_name = "atlas-renderer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_atlas-renderer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_atlas-renderer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "atlas-production-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "atlas-production-topic-data-topic-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "atlas-production-data-pipeline-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "atlas-production-topic-data-topic-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-atlas-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-atlas-us-east4",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_03" = {
    bucket = "gcp-rahul-images-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_04" = {
    bucket = "gcp-rahul-images-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}



/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "atlas-renderer" = {
    service_name                  = "atlas-renderer"
    datadog_service_name          = "atlas-renderer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "atlas-renderer@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "atlas-renderer"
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
        name = "prod_aws_atlas-renderer"
        secret = {
          secret = "prod_aws_atlas-renderer",
          items = {
            path    = "prod_aws_atlas-renderer.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_atlas-renderer"
        secret = {
          secret = "prod_us_atlas-renderer",
          items = {
            path    = "prod_us_atlas-renderer.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/atlas-service/rahul-atlas-service:production"
        container_name  = "rahul-atlas-renderer"
        ports = {
          container_port = 8081
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"

        }

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "2000m"
            memory = "8Gi"
          }
        }

        volume_mounts = [
          { name       = "prod_aws_atlas-renderer",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "prod_us_atlas-renderer",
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
            port         = 8081
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 120
          period_seconds        = 120
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8081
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
