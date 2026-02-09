/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "atlas-renderer"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "atlas-renderer",
      region      = "us-east4"
    }
  }
}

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
    secret_name = "staging_aws_atlas-renderer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_atlas-renderer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "atlas-staging-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "atlas-staging-topic-data-topic-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "atlas-staging-data-pipeline-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "atlas-staging-topic-data-topic-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul",
    role   = "roles/storage.objectUser"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul",
    role   = "roles/storage.bucketViewer"
  }
}



/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "atlas-renderer" = {
    service_name                  = "dev-atlas-renderer-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "atlas-renderer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "atlas-renderer@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "atlas-renderer"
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
        name = "staging_aws_atlas-renderer"
        secret = {
          secret = "staging_aws_atlas-renderer",
          items = {
            path    = "staging_aws_atlas-renderer.json",
            version = "2"
          }
        }
      },
      {
        name = "staging_atlas-renderer"
        secret = {
          secret = "staging_atlas-renderer",
          items = {
            path    = "staging_atlas-renderer.json",
            version = "16"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/atlas-renderer/atlas-renderer:staging-3"
        container_name  = "rahul-atlas-renderer"
        ports = {
          container_port = 8081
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
          { name       = "staging_aws_atlas-renderer",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "staging_atlas-renderer",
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
