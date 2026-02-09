service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "employee-visit-reservation-handler"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "employee-visit-reservation-handler",
      region      = "us-east4"
    }
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "employee-visit-reservation-handler-staging-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "employee-visit-reservation-handler-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "employee-visit-reservation-handler-staging-queue-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "employee-visit-reservation-handler-dlq-staging-queue"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "employee-visit-reservation-handler-dlq-staging-queue" = {
    topic_name = "employee-visit-reservation-handler-dlq-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "employee-visit-reservation-handler-dlq-staging-queue-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

/******************************************
  IAM Configs ---
 *****************************************/
service_account_configs = {
  employee-visit-reservation-handler = {
    service_account_name = "employee-reservation-handler"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_employee-visit-reservation-handler",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_employee-visit-reservation-handler",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_employee-visit-reservation-handler_mysql-ro",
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
      topic_name = "employee-visit-reservation-handler-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "employee-visit-reservation-handler-dlq-staging-queue"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "employee-visit-reservation-handler-staging-queue-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "employee-visit-reservation-handler-dlq-staging-queue-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


/******************************************
  Cloud Run Configs ---
 *****************************************/

cloud_run = {
  "employee-visit-reservation-handler" = {
    service_name                  = "dev-emp-visit-reservation-handler-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "employee-visit-reservation-handler"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "employee-reservation-handler@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "employee-visit-reservation-handler"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_employee-visit-reservation-handler"
        secret = { secret = "staging_aws_employee-visit-reservation-handler",
        items = { path = "staging_aws_employee-visit-reservation-handler.json", version = "2" } }
      },
      {
        name = "staging_employee-visit-reservation-handler"
        secret = { secret = "staging_employee-visit-reservation-handler",
        items = { path = "staging_employee-visit-reservation-handler.json", version = "15" } }
      },
      {
        name = "staging_employee-visit-reservation-handler_mysql-ro"
        secret = { secret = "staging_employee-visit-reservation-handler_mysql-ro",
        items = { path = "staging_employee-visit-reservation-handler_mysql-ro.json", version = "7" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/employee-visit-reservation-handler/employee-visit-reservation-handler:staging"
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
          { name = "staging_aws_employee-visit-reservation-handler",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_employee-visit-reservation-handler",
          mount_path = "/etc/env-secrets.d/20_secrets" },

          { name = "staging_employee-visit-reservation-handler_mysql-ro",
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }

  }
}

