service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  notifications-activity = {
    service_account_name = "notifications-activity-sa"
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_notifications-activity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_notifications-activity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "notifications-activity-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "notifications-activity-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/


cloud_run = {
  "notifications-activity" = {
    service_name                  = "notifications-activity"
    datadog_service_name          = "notifications-activity"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "notifications-activity-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-eu"
      purpose = "notifications-activity"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_notifications-activity"
        secret = {
          secret = "prod_aws_notifications-activity"
          items = {
            path    = "prod_aws_notifications-activity.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_notifications-activity"
        secret = {
          secret = "prod_eu_notifications-activity"
          items = {
            path    = "prod_eu_notifications-activity.json"
            version = "5"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notifications-activity/notifications-activity:production"
        container_name  = "notifications-activity"
        ports = {
          container_port = 54421
          name           = "http1"
        }
        container_args = ["npm", "--workspace", "notifications-activity", "start"]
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
            name       = "prod_aws_notifications-activity"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_notifications-activity"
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
            port         = 54421
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 35
          period_seconds        = 35
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 54421
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 6
    }
  }
}
