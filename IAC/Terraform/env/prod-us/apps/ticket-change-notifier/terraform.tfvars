service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  ticket-change-notifier = {
    service_account_name = "ticket-change-notifier-sa"
  }
}

/******************************************
  IAM Bindings
*******************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_ticket-change-notifier",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_ticket-change-notifier-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_aws_ticket-change-notifier",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "ticket-change-notifier" = {
    service_name                  = "ticket-change-notifier"
    datadog_service_name          = "ticket-change-notifier"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "ticket-change-notifier-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "ticket-change-notifier"
    }
    volumes = [
      {
        name = "prod_aws_ticket-change-notifier"
        secret = {
          secret = "prod_aws_ticket-change-notifier"
          items = {
            path    = "prod_aws_ticket-change-notifier.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_ticket-change-notifier"
        secret = {
          secret = "prod_us_ticket-change-notifier"
          items = {
            path    = "prod_us_ticket-change-notifier.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_ticket-change-notifier-mysql-ro"
        secret = {
          secret = "prod_us_ticket-change-notifier-mysql-ro"
          items = {
            path    = "prod_us_ticket-change-notifier-mysql-ro.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-ticket-change-notifier-gar/ticket-change-notifier:production"
        container_name  = "ticket-change-notifier"
        ports = {
          container_port = 9746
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
            name       = "prod_aws_ticket-change-notifier"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_ticket-change-notifier"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_ticket-change-notifier-mysql-ro"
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
            port         = 9746
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9746
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 4
    }
  }
}
