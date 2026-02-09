service_project_id = "rbn-development"
# cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
# cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-user-digest-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "user-digest",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  user-digest = {
    service_account_name = "user-digest"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_user-digest_cron_user-digest",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "weekly-digest-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "weekly-digest-staging" = {
    topic_name = "weekly-digest-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-user-digest-us-east4" = {
    name                  = "dev-user-digest-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-user-digest-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 14 * * 1"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-user-digest-us-east4" = {
    name                          = "dev-user-digest-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "user-digest"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-user-digest-gar/user-digest:staging-1"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_user-digest_cron_user-digest"
        secret = {
          secret_name = "staging_user-digest_cron_user-digest"
          items = [{
            path    = "staging_user-digest_cron_user-digest.json"
            version = "7"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_user-digest_cron_user-digest"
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
      environment = "dev",
      region      = "us-east4"
    }
    launch_stage      = "GA"
    startup_cpu_boost = true
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "user-digest@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}
