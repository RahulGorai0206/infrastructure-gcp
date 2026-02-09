service_project_id = "rahul-production-us"

/******************************************
  Artifact Repository
 *****************************************/


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "retention-entity-fetcher-results-queue-production-topic-us-east4" = {
    topic_name = "retention-entity-fetcher-results-queue-production-topic-us-east4"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "retention-entity-fetcher-results-queue-prod-us-subscription-us-east4"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = false
        dead_letter_topic            = "retention-entity-fetcher-results-dlq-production-us-east4"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "retention-entity-fetcher-results-dlq-production-us-east4" = {
    service_project_id = "rahul-production-us"
    topic_name         = "retention-entity-fetcher-results-dlq-production-us-east4"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "retention-entity-fetcher-results-dlq-prod-us-subscription-us-east4" // A subscription to pull failed messages
      }
    ]
  },
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  retention-entity-fetcher = {
    service_account_name = "retention-entity-fetcher"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "retention-entity-fetcher-results-bucket-prod-us-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "retention-entity-fetcher-results-bucket-prod-us-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_retention-entity-fetcher_cron_retention-entity-fetcher",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_retention-entity-fetcher_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "prod-us-retention-entity-fetcher-us-east4" = {
    name                  = "prod-us-retention-entity-fetcher-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "prod-us-retention-entity-fetcher-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/30 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "prod-us-retention-entity-fetcher-us-east4" = {
    name                          = "prod-us-retention-entity-fetcher-us-east4-cr-job"
    datadog_service_name          = "retention-entity-fetcher"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/retention-entity-fetcher/retention-entity-fetcher:production-1"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_us_retention-entity-fetcher_cron_retention-entity-fetcher"
        secret = {
          secret_name = "prod_us_retention-entity-fetcher_cron_retention-entity-fetcher"
          items = [{
            path    = "prod_us_retention-entity-fetcher_cron_retention-entity-fetcher.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_retention-entity-fetcher_mysql-ro"
        secret = {
          secret_name = "prod_us_retention-entity-fetcher_mysql-ro"
          items = [{
            path    = "prod_us_retention-entity-fetcher_mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_us_retention-entity-fetcher_cron_retention-entity-fetcher"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_retention-entity-fetcher_mysql-ro"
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
      environment = "prod-us",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "retention-entity-fetcher@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "5400s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}

# ----------------------------------------------------
# GCS Notifications ---
# ----------------------------------------------------

gcs_notifications = {
  prod-us-landfill-entity-fetcher-us-east4 = {
    bucket_name       = "retention-entity-fetcher-results-bucket-prod-us-us-east4"
    pubsub_topic_name = "retention-entity-fetcher-results-queue-production-topic-us-east4"
    event_types       = ["OBJECT_FINALIZE"]
  }
}

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  "retention-entity-fetcher-results-bucket-prod-us-us-east4" = {
    app_name           = "retention-entity-fetcher-results-bucket-prod-us-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "retention-entity-fetcher"
      region      = "us-east4"
    }
    retention_policy = null
  }
}
