service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "automatic-desk-booking-service"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "automatic-desk-booking-service",
      region      = "us-east4"
    }
  }
}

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
    secret_name = "staging_aws_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_automatic-desk-booking-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federationreservation",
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
      topic_name = "automatic-desk-booking-service-dlq-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "automatic-desk-booking-service-queue-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "automatic-desk-booking-service-dlq-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "automatic-desk-booking-service-queue-staging"
      role              = "roles/pubsub.subscriber"
    }
  }
}


/******************************************
  Cloud Run Configs ---
 *****************************************/
cloud_run = {
  "automatic-desk-booking-service" = {
    service_name                  = "dev-automatic-desk-booking-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "automatic-desk-booking-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "automatic-desk-booking-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "automatic-desk-booking-service"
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
        name = "staging_aws_automatic-desk-booking-service"
        secret = { secret = "staging_aws_automatic-desk-booking-service",
        items = { path = "staging_aws_automatic-desk-booking-service.json", version = "1" } }
      },
      {
        name = "staging_automatic-desk-booking-service"
        secret = { secret = "staging_automatic-desk-booking-service",
        items = { path = "staging_automatic-desk-booking-service.json", version = "26" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/automatic-desk-booking-service/automatic-desk-booking-service:dev"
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
          { name = "staging_aws_automatic-desk-booking-service",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_automatic-desk-booking-service",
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
