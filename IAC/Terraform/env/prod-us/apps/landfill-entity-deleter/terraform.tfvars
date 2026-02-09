service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  landfill-entity-deleter = {
    service_account_name = "landfill-entity-deleter-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_landfill-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_landfill-entity-deleter",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_landfill-entity-deleter-mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "landfill-entity-fetcher-results-queue-production-subscription-us-east4"
      role              = "roles/pubsub.subscriber"
    }
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-production-us-east4",
    role   = "roles/storage.objectUser"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-production-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "landfill-entity-deleter" = {
    service_name                  = "landfill-entity-deleter"
    datadog_service_name          = "landfill-entity-deleter"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "landfill-entity-deleter-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "landfill-entity-deleter"
    }
    volumes = [
      {
        name = "prod_aws_landfill-entity-deleter"
        secret = {
          secret = "prod_aws_landfill-entity-deleter"
          items = {
            path    = "prod_aws_landfill-entity-deleter.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_landfill-entity-deleter"
        secret = {
          secret = "prod_us_landfill-entity-deleter"
          items = {
            path    = "prod_us_landfill-entity-deleter.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_landfill-entity-deleter-mysql-rw"
        secret = {
          secret = "prod_us_landfill-entity-deleter-mysql-rw"
          items = {
            path    = "prod_us_landfill-entity-deleter-mysql-rw.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/landfill-entity-deleter/landfill-entity-deleter:production"
        container_name  = "landfill-entity-deleter"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_landfill-entity-deleter"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_landfill-entity-deleter"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_landfill-entity-deleter-mysql-rw"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }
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
