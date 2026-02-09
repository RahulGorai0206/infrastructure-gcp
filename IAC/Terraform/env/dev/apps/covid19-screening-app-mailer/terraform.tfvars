service_project_id = "rbn-development"

service_account_configs = {
  covid19-screening-app-mailer = {
    service_account_name = "covid19-screening-app-mailer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "scheduler-staging-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "health-checkpoints-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "staging-covid-19-screening-app-seat-reservations-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


cloud_run = {
  "covid19-screening-app-mailer" = {
    service_name                  = "dev-covid19-screening-app-mailer-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "covid19-screening-app-mailer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "covid19-screening-app-mailer@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "covid19-screening-app-mailer"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_covid19-screening-app"
        secret = {
          secret = "staging_aws_covid19-screening-app",
          items = {
            path    = "staging_aws_covid19-screening-app.json",
            version = "2"
          }
        }
      },
      {
        name = "staging_covid19-screening-app"
        secret = { secret = "staging_covid19-screening-app",
        items = { path = "staging_covid19-screening-app.json", version = "21" } }
      },
      {
        name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron"
        secret = { secret = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
        items = { path = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron.json", version = "4" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:staging3"

        container_name = "covid19-screening-app-mailer"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        # container_command = ["npm"]
        container_args = ["npm", "run", "start:mailer"]
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          { name = "staging_aws_covid19-screening-app",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_covid19-screening-app",
          mount_path = "/etc/env-secrets.d/20_secrets" },
          { name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
          mount_path = "/etc/env-secrets.d/30_secrets" }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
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
