service_project_id = "rahul-production-us"

/******************************************
  Details of IAM resources
 *****************************************/
/******************************************
  Details of IAM resources
 *****************************************/
service_account_configs = {
  automatic-desk-booking-service = {
    service_account_name = "automatic-desk-booking-service"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_federationreservation",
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
      topic_name = "automatic-desk-booking-service-queue-production-dlq"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "automatic-desk-booking-service-queue-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "automatic-desk-booking-service-queue-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "automatic-desk-booking-service-queue-production"
      role              = "roles/pubsub.subscriber"
    }
  }
}



/******************************************
  Details of Cloud Run
*******************************************/
cloud_run = {
  "automatic-desk-booking-service" = {
    service_name                  = "automatic-desk-booking-service"
    datadog_service_name          = "automatic-desk-booking-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "automatic-desk-booking-service@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "automatic-desk-booking-service"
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
        name = "prod_aws_automatic-desk-booking-service"
        secret = { secret = "prod_aws_automatic-desk-booking-service",
        items = { path = "prod_aws_automatic-desk-booking-service.json", version = "latest" } }
      },
      {
        name = "prod_us_automatic-desk-booking-service"
        secret = { secret = "prod_us_automatic-desk-booking-service",
        items = { path = "prod_us_automatic-desk-booking-service.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/automatic-desk-booking-service/automatic-desk-booking-service:production"
        container_name  = "rahul-automatic-desk-booking-service"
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
          { name = "prod_aws_automatic-desk-booking-service",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "prod_us_automatic-desk-booking-service",
          mount_path = "/etc/env-secrets.d/20_secrets" }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 20
          period_seconds        = 20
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
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }
  }
}
