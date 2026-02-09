service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-custom-resource-platform-data-consumer = {
    service_account_name = "fed-custom-rsc-plat-data-con"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-custom-resource-pdc",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-custom-resource-pdc",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-custom-resource-platform-data-consumer" = {
    service_name                  = "fed-custom-res-plat-data-consumer"
    datadog_service_name          = "federation-custom-resource-platform-data-consumer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-custom-rsc-plat-data-con@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "federation-custom-resource-platform-data-consumer"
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
        name = "prod_aws_federation-custom-resource-pdc"
        secret = {
          secret = "prod_aws_federation-custom-resource-pdc"
          items = {
            path    = "prod_aws_federation-custom-resource-pdc.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-custom-resource-pdc"
        secret = {
          secret = "prod_us_federation-custom-resource-pdc"
          items = {
            path    = "prod_us_federation-custom-resource-pdc.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production-platform-data-consumer"
        container_name  = "federation-custom-resource-platform-data-consumer"
        ports = {
          container_port = 9747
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
            name       = "prod_aws_federation-custom-resource-pdc"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-custom-resource-pdc"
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
            port         = 9747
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
            port         = 9747
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"

    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }
  }
}



/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "custom-resource-production-platform-event-queue" = {
    topic_name = "custom-resource-production-platform-event-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "custom-resource-production-platform-event-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-production-platform-event-queue-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "custom-resource-production-platform-event-queue-dlq" = {
    topic_name = "custom-resource-production-platform-event-queue-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-production-platform-event-queue-dlq-subscription"
      }
    ]
  }
}
