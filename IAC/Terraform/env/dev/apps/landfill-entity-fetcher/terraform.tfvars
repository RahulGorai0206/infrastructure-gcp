service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "landfill-entity-fetcher"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "landfill-entity-fetcher",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "landfill-entity-fetcher-results-queue-staging-topic-us-east4" = {
    topic_name = "landfill-entity-fetcher-results-queue-staging-topic-us-east4"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "landfill-entity-fetcher-results-queue-staging-subscription-us-east4"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = false
        dead_letter_topic            = "landfill-entity-fetcher-results-dlq-staging-us-east-1"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  }
  "landfill-entity-fetcher-results-dlq-staging-us-east-1" = {
    service_project_id = "rbn-development"
    topic_name         = "landfill-entity-fetcher-results-dlq-staging-us-east-1"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "landfill-entity-fetcher-results-dlq-staging-subscription-us-east-1" // A subscription to pull failed messages
      }
    ]
  },
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------


service_account_configs = {
  landfill-entity-fetcher = {
    service_account_name = "landfill-entity-fetcher"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_landfill-entity-fetcher_cron_landfill-entity-fetcher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_landfill-entity-fetcher_cron_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_viewer" = {
    bucket = "gcp-landfill-entity-fetcher-results-bucket-staging-us-east4",
    role   = "roles/storage.objectUser"
  }
}



# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-landfill-entity-fetcher-us-east4" = {
    name                          = "dev-landfill-entity-fetcher-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "landfill-entity-fetcher"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/landfill-entity-fetcher/landfill-entity-fetcher:staging-1"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_landfill-entity-fetcher_cron_landfill-entity-fetcher"
        secret = {
          secret_name = "staging_landfill-entity-fetcher_cron_landfill-entity-fetcher"
          items = [{
            path    = "staging_landfill-entity-fetcher_cron_landfill-entity-fetcher.json"
            version = "latest"
          }]
        }
      },
      {
        name = "staging_landfill-entity-fetcher_cron_mysql-ro"
        secret = {
          secret_name = "staging_landfill-entity-fetcher_cron_mysql-ro"
          items = [{
            path    = "staging_landfill-entity-fetcher_cron_mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_landfill-entity-fetcher_cron_landfill-entity-fetcher"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_landfill-entity-fetcher_cron_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_secrets"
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
      environment = "dev",
      purpose     = "landfill-entity-fetcher",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 1
    parallelism           = 1
    service_account_email = "landfill-entity-fetcher@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-landfill-entity-fetcher-us-east4" = {
    name                  = "dev-landfill-entity-fetcher-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-landfill-entity-fetcher-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 0 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ----------------------------------------------------
# GCS Notifications ---
# ----------------------------------------------------

gcs_notifications = {
  dev-landfill-entity-fetcher-us-east4 = {
    bucket_name       = "gcp-landfill-entity-fetcher-results-bucket-staging-us-east4"
    pubsub_topic_name = "landfill-entity-fetcher-results-queue-staging-topic-us-east4"
    event_types       = ["OBJECT_FINALIZE"]
  }
}
