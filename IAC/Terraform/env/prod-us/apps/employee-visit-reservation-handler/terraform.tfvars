service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  employee-visit-reservation-handler = {
    service_account_name = "employee-reservation-handler"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_employee-visit-reservation-handler",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_employee-visit-reservation-handler",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_employee-visit-reservation-handler-mysql-ro",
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
      topic_name = "employee-visit-reservation-handler-production-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "employee-visit-reservation-handler-dlq-production-queue"
      role       = "roles/pubsub.publisher"
    }
    "topic-publisher-03" = {
      topic_name = "production-google-work-location-google-writer-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-04" = {
      topic_name = "automatic-desk-booking-service-queue-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "employee-visit-reservation-handler-production-queue-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "employee-visit-reservation-handler-dlq-production-queue-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "employee-visit-reservation-handler" = {
    service_name                  = "employee-visit-reservation-handler"
    datadog_service_name          = "employee-visit-reservation-handler"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "employee-reservation-handler@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "employee-visit-reservation-handler"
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
        name = "prod_aws_employee-visit-reservation-handler"
        secret = { secret = "prod_aws_employee-visit-reservation-handler",
        items = { path = "prod_aws_employee-visit-reservation-handler.json", version = "latest" } }
      },
      {
        name = "prod_us_employee-visit-reservation-handler"
        secret = { secret = "prod_us_employee-visit-reservation-handler",
        items = { path = "prod_us_employee-visit-reservation-handler.json", version = "latest" } }
      },
      {
        name = "prod_us_employee-visit-reservation-handler-mysql-ro"
        secret = { secret = "prod_us_employee-visit-reservation-handler-mysql-ro",
        items = { path = "prod_us_employee-visit-reservation-handler-mysql-ro.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/employee-visit-reservation-handler/employee-visit-reservation-handler:production"
        container_name  = "rahul-employee-visit-reservation-handler"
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
          { name = "prod_aws_employee-visit-reservation-handler",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "prod_us_employee-visit-reservation-handler",
          mount_path = "/etc/env-secrets.d/20_secrets" },

          { name = "prod_us_employee-visit-reservation-handler-mysql-ro",
          mount_path = "/etc/env-secrets.d/30_secrets" }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          tcp_socket = {
            port = 8080
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }

  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "employee-visit-reservation-handler-production-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "employee-visit-reservation-handler-production-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "employee-visit-reservation-handler-production-queue-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "employee-visit-reservation-handler-dlq-production-queue"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "employee-visit-reservation-handler-dlq-production-queue" = {
    topic_name = "employee-visit-reservation-handler-dlq-production-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "employee-visit-reservation-handler-dlq-production-queue-subscription" // A subscription to pull failed messages
      }
    ]
  }
}
