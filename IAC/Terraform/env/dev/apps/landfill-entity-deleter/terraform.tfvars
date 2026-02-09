service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "landfill-entity-deleter"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "landfill-entity-deleter",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  landfill-entity-deleter = {
    service_account_name = "landfill-entity-deleter"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_landfill-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_landfill-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_landfill-entity-deleter_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "landfill-entity-fetcher-results-queue-staging-subscription-us-east4"
      role              = "roles/pubsub.subscriber"
    }
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-staging-us-east4",
    role   = "roles/storage.objectUser"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-staging-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}


cloud_run = {
  "landfill-entity-deleter" = {
    service_name                  = "dev-landfill-entity-deleter-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "landfill-entity-deleter"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "landfill-entity-deleter@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "landfill-entity-deleter"
    }
    volumes = [
      {
        name = "staging_aws_landfill-entity-deleter"
        secret = {
          secret = "staging_aws_landfill-entity-deleter"
          items = {
            path    = "staging_aws_landfill-entity-deleter.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_landfill-entity-deleter"
        secret = {
          secret = "staging_landfill-entity-deleter"
          items = {
            path    = "staging_landfill-entity-deleter.json"
            version = "latest"
          }
        }
      },
      {
        name = "staging_landfill-entity-deleter_mysql-rw"
        secret = {
          secret = "staging_landfill-entity-deleter_mysql-rw"
          items = {
            path    = "staging_landfill-entity-deleter_mysql-rw.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/landfill-entity-deleter/landfill-entity-deleter:staging-1"
        container_name  = "landfill-entity-deleter"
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
          {
            name       = "staging_aws_landfill-entity-deleter"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_landfill-entity-deleter"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_landfill-entity-deleter_mysql-rw"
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
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}
