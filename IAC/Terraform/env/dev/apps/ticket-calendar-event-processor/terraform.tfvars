/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-ticket-calendar-event-processor-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "ticket-calendar-event-processor",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  ticket-calendar-event-processor = {
    service_account_name = "ticket-calendar-event-proc"
    # custom_role_id          = "ticket_calendar_event_processor_role"
    # custom_role_permissions = ["storage.objects.get", "storage.objects.list"]
    # project_level_roles     = ["roles/secretmanager.secretAccessor", "roles/storage.objectUser", "projects/rbn-development/roles/ticket_calendar_event_processor_role"]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_ticket-calendar-event-processor",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_ticket-calendar-event-processor",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_ticket-calendar-event-processor_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "ticket-calendar-event-processor" = {
    service_name                  = "dev-ticket-calendar-event-processor-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "ticket-calendar-event-processor"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "ticket-calendar-event-proc@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "ticket-calendar-event-processor"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_ticket-calendar-event-processor"
        secret = {
          secret = "staging_aws_ticket-calendar-event-processor"
          items = {
            path    = "staging_aws_ticket-calendar-event-processor.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_ticket-calendar-event-processor"
        secret = {
          secret = "staging_ticket-calendar-event-processor"
          items = {
            path    = "staging_ticket-calendar-event-processor.json"
            version = "6"
          }
        }
      },
      {
        name = "staging_ticket-calendar-event-processor_mysql-ro"
        secret = {
          secret = "staging_ticket-calendar-event-processor_mysql-ro"
          items = {
            path    = "staging_ticket-calendar-event-processor_mysql-ro.json"
            version = "3"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-ticket-calendar-event-processor-gar/ticket-calendar-event-processor:staging-15"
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
            name       = "staging_aws_ticket-calendar-event-processor"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_ticket-calendar-event-processor"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_ticket-calendar-event-processor_mysql-ro"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
