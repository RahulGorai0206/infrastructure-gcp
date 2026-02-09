service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  visit-draft-publisher = {
    service_account_name = "visit-draft-publisher-sa"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "visit-draft-publisher-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "visit-draft-publisher-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_visit-draft-publisher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_visit-draft-publisher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Secret Manager
 *****************************************/

secret_manager = {
  prod_us_visit-draft-publisher = {
    id = "prod_us_visit-draft-publisher"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "visit-draft-publisher-production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "visit-draft-publisher-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "visit-draft-publisher-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-draft-publisher-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
  "visit-draft-publisher-production-dlq" = {
    topic_name = "visit-draft-publisher-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-draft-publisher-production-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "visit-draft-publisher" = {
    service_name                  = "visit-draft-publisher"
    datadog_service_name          = "visit-draft-publisher"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "visit-draft-publisher-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "visit-draft-publisher"
    }
    volumes = [
      {
        name = "prod_aws_visit-draft-publisher"
        secret = {
          secret = "prod_aws_visit-draft-publisher"
          items = {
            path    = "prod_aws_visit-draft-publisher.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_visit-draft-publisher"
        secret = {
          secret = "prod_us_visit-draft-publisher"
          items = {
            path    = "prod_us_visit-draft-publisher.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-visit-draft-publisher-gar/visit-draft-publisher:production"
        container_name  = "visit-draft-publisher"
        ports = {
          container_port = 4022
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
            name       = "prod_aws_visit-draft-publisher"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_visit-draft-publisher"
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
            port         = 4022
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 4022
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
