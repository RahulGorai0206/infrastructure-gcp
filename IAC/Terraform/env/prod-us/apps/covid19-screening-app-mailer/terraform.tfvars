service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  covid19-screening-app-mailer = {
    service_account_name = "covid19-screening-app-mailer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "scheduler-production-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "production-health-checkpoints"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "production-covid-19-screening-app-seat-reservations-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "covid19-screening-app-mailer" = {
    service_name                  = "covid19-screening-app-mailer"
    datadog_service_name          = "covid19-screening-app-mailer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "covid19-screening-app-mailer@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "covid19-screening-app-mailer"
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
        name = "prod_aws_covid19-screening-app"
        secret = {
          secret = "prod_aws_covid19-screening-app",
          items = {
            path    = "prod_aws_covid19-screening-app.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_covid19-screening-app"
        secret = { secret = "prod_us_covid19-screening-app",
        items = { path = "prod_us_covid19-screening-app.json", version = "latest" } }
      },
      {
        name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron"
        secret = { secret = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
        items = { path = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:production"

        container_name = "covid19-screening-app-mailer"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        container_args = ["npm", "run", "start:mailer"]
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
          { name = "prod_aws_covid19-screening-app",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "prod_us_covid19-screening-app",
          mount_path = "/etc/env-secrets.d/20_secrets" },
          { name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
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
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }
  }
}
