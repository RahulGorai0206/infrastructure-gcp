service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  email-service = {
    service_account_name = "email-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_email-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_email-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "rahul-email-pubsub-subscription-production"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "rahul_email_queue_production_dlq_subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "email-service" = {
    service_name                  = "email-service"
    datadog_service_name          = "email-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "email-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "email-service"
    }
    volumes = [
      {
        name = "prod_aws_email-service"
        secret = {
          secret = "prod_aws_email-service"
          items = {
            path    = "prod_aws_email-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_email-service"
        secret = {
          secret = "prod_us_email-service"
          items = {
            path    = "prod_us_email-service.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image   = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-email-service-gar/rahul-email-service:production"
        container_name    = "email-service"
        container_command = []
        container_args    = ["/usr/local/bin/rahul-email-service"]
        ports = {
          container_port = 4114
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        env_secret_vars = {
          "ENV_SECRETS" = {
            secret  = "prod_us_email-service"
            version = "latest"
          }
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
            name       = "prod_aws_email-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_email-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/health"
            port         = 4114
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/health"
            port         = 4114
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

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "rahul_email_queue_production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "rahul_email_queue_production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-email-pubsub-subscription-production"
        ack_deadline_seconds         = 20
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul_email_queue_production_dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "rahul_email_queue_production_dlq" = {
    topic_name = "rahul_email_queue_production_dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul_email_queue_production_dlq_subscription"
      }
    ]
  }
}
