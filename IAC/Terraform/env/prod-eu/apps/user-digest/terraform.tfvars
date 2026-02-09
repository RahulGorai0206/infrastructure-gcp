service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  user-digest = {
    service_account_name = "user-digest-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_user-digest-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "weekly-digest-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

/******************************************
  Details of Cloud Run Job
*******************************************/

cloud_run_jobs = {
  "user-digest-job" = {
    name                          = "user-digest-job"
    datadog_service_name          = "user-digest-job"
    location                      = "europe-west3"
    service_account_email         = "user-digest-sa@rahul-production-eu.iam.gserviceaccount.com"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-digest-gar/user-digest:prod-production"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_eu_user-digest-cron"
        secret = {
          secret_name = "prod_eu_user-digest-cron"
          items = [{
            path    = "prod_eu_user-digest-cron.json"
            version = "2"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_eu_user-digest-cron"
        mount_path = "/etc/env-secrets.d/01_secrets"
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
      region      = "eu-west3"
    }
    launch_stage      = "GA"
    cpu_idle          = false
    startup_cpu_boost = true
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries = 3
    parallelism = 1
    task_count  = 1
    timeout     = "600s"
  }
}

/******************************************
  Details of Scheduler Jobs
*******************************************/

scheduler_jobs = {
  "user-digest-job" = {
    name                  = "user-digest-scheduler"
    region                = "europe-west3"
    target_service_name   = "user-digest-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 14 * * 1"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "weekly-digest-production" = {
    topic_name = "weekly-digest-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "production-weekly-digest-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "production-weekly-digest-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "production-weekly-digest-dlq" = {
    topic_name = "production-weekly-digest-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "production-weekly-digest-dlq"
      }
    ]
  }
}
