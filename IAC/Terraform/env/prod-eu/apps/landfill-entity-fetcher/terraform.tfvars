service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  landfill-entity-fetcher = {
    service_account_name = "landfill-entity-fetcher-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_landfill-entity-fetcher-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_landfill-entity-fetcher-cron-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_viewer" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-production-eu-west3",
    role   = "roles/storage.objectUser"
  }
}

/******************************************
  Details of Cloud Run Job
 *****************************************/

cloud_run_jobs = {
  "landfill-entity-fetcher-job" = {
    name                          = "landfill-entity-fetcher-job"
    datadog_service_name          = "landfill-entity-fetcher-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/landfill-entity-fetcher/landfill-entity-fetcher:production"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_eu_landfill-entity-fetcher-cron"
        secret = {
          secret_name = "prod_eu_landfill-entity-fetcher-cron"
          items = [{
            path    = "prod_eu_landfill-entity-fetcher-cron.json"
            version = "3"
          }]
        }
      },
      {
        name = "prod_eu_landfill-entity-fetcher-cron-mysql-ro"
        secret = {
          secret_name = "prod_eu_landfill-entity-fetcher-cron-mysql-ro"
          items = [{
            path    = "prod_eu_landfill-entity-fetcher-cron-mysql-ro.json"
            version = "4"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_eu_landfill-entity-fetcher-cron"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_eu_landfill-entity-fetcher-cron-mysql-ro"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
    ]

    exec = true
    labels = {
      environment = "prod-eu",
      purpose     = "landfill-entity-fetcher",
      region      = "eu-west3"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 1
    parallelism           = 1
    service_account_email = "landfill-entity-fetcher-sa@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
  }
}

/******************************************
   Details of Scheduler Jobs
*****************************************/

scheduler_jobs = {
  "landfill-entity-fetcher-job" = {
    name                  = "landfill-entity-fetcher-sched-job"
    region                = "europe-west3"
    target_service_name   = "landfill-entity-fetcher-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 0 * * *"
    paused                = true
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of GCS Notifications
 *****************************************/

gcs_notifications = {
  prod-eu-landfill-entity-fetcher = {
    bucket_name       = "gcp-landfill-entity-fetcher-results-bucket-production-eu-west3"
    pubsub_topic_name = "landfill-entity-fetcher-results-queue-production-topic-eu-west3"
    event_types       = ["OBJECT_FINALIZE"]
  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "landfill-entity-fetcher-results-queue-production-topic-eu-west3" = {
    topic_name = "landfill-entity-fetcher-results-queue-production-topic-eu-west3"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "landfill-entity-fetcher-results-queue-production-subscription-eu-west3"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = false
        dead_letter_topic            = "landfill-entity-fetcher-results-dlq-production-eu-west3"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "landfill-entity-fetcher-results-dlq-production-eu-west3" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "landfill-entity-fetcher-results-dlq-production-eu-west3"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "landfill-entity-fetcher-results-dlq-production-subscription-eu-west3"
      }
    ]
  }
}
