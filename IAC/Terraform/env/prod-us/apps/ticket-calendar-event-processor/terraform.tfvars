service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
*******************************************/
service_account_configs = {
  ticket-calendar-event-processor = {
    service_account_name = "ticket-calendar-event-proc-sa"
  }
}

/******************************************
  Details of IAM Bindings
*******************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_ticket-calendar-event-processor",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_ticket-calendar-event-processor",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_ticket-calendar-event-processor-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/
cloud_run = {
  "ticket-calendar-event-processor" = {
    service_name                  = "ticket-calendar-event-processor"
    datadog_service_name          = "ticket-calendar-event-processor"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "ticket-calendar-event-proc-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "ticket-calendar-event-processor"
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
        name = "prod_aws_ticket-calendar-event-processor"
        secret = {
          secret = "prod_aws_ticket-calendar-event-processor"
          items = {
            path    = "prod_aws_ticket-calendar-event-processor.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_ticket-calendar-event-processor"
        secret = {
          secret = "prod_us_ticket-calendar-event-processor"
          items = {
            path    = "prod_us_ticket-calendar-event-processor.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_ticket-calendar-event-processor-mysql-ro"
        secret = {
          secret = "prod_us_ticket-calendar-event-processor-mysql-ro"
          items = {
            path    = "prod_us_ticket-calendar-event-processor-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-ticket-calendar-event-processor-gar/ticket-calendar-event-processor:production"
        container_name  = "ticket-calendar-event-processor"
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
            name       = "prod_aws_ticket-calendar-event-processor"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_ticket-calendar-event-processor"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_ticket-calendar-event-processor-mysql-ro"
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
          initial_delay_seconds = 10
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
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}
