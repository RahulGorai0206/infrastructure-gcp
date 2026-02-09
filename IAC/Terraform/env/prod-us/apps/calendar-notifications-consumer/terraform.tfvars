service_project_id = "rahul-production-us"

/******************************************
  Details of Artifact Repository
 *****************************************/


# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  calendar-notifications-consumer = {
    service_account_name = "calendar-notifications-cons"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_calendar-notifications-consumer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "unhealthy-calendars-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}
# ----------------------------------------------------
# Cloud Run Service ---
# ----------------------------------------------------

cloud_run = {
  "calendar-notifications-consumer" = {
    service_name                  = "calendar-notifications-consumer"
    datadog_service_name          = "calendar-notifications-consumer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "calendar-notifications-cons@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "calendar-notifications-consumer"
    }
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-calendar-notifications-consumer-gar/calendar-notifications-consumer:production"
        container_name  = "calendar-notifications-consumer"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          # Pub/Sub subscription to pull from
          "PUBSUB_SUBSCRIPTION" = "unhealthy-calendars-production-subscription"
        }
        env_secret_vars = {
          "ENV_SECRETS" = {
            secret  = "prod_us_calendar-notifications-consumer"
            version = "latest"
          }
        }

        resources = {
          cpu_idle = false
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

# ----------------------------------------------------
# Secret Manager ---
# ----------------------------------------------------
# Note: Secret already exists in GCP, managed outside of Terraform
# secret_manager = {
#   secret_manager_001 = {
#     id = "prod_us_calendar-notifications-consumer"
#     labels = {
#       env     = "prod-us"
#       region  = "us-east4"
#       purpose = "calendar-notifications-consumer"
#     }
#   }
# }
