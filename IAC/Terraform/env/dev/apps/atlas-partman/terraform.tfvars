service_project_id = "rbn-development"

service_account_configs = {
  atlas-partman = {
    service_account_name = "atlas-partman"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_atlas-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_atlas-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_atlas-service_cron_atlas-partman",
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
      topic_name = "atlas-staging-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "atlas-staging-topic-data-topic-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "atlas-staging-data-pipeline-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "atlas-staging-topic-data-topic-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-atlas-partman-us-east4" = {
    name                  = "dev-atlas-partman-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-atlas-partman-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "15 2-5 * * *"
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
  "dev-atlas-partman-us-east4" = {
    name                          = "dev-atlas-partman-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "atlas-partman"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/atlas-service/atlas-partman:staging-3"
    cloud_run_deletion_protection = true
    container_command             = ["node", "/rahul-atlas-service/dist/jobs/httpPartman.js"]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_atlas-service"
        secret = {
          secret_name = "staging_aws_atlas-service"
          items = [{
            path    = "staging_aws_atlas-service.json"
            version = "2"
          }]
        }
      },
      {
        name = "staging_atlas-service"
        secret = {
          secret_name = "staging_atlas-service"
          items = [{
            path    = "staging_atlas-service.json"
            version = "48"
          }]
        }
      },
      {
        name = "staging_atlas-service_cron_atlas-partman"
        secret = {
          secret_name = "staging_atlas-service_cron_atlas-partman"
          items = [{
            path    = "staging_atlas-service_cron_atlas-partman.json"
            version = "4"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_atlas-service"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_atlas-service_cron_atlas-partman"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "staging_atlas-service"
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
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "atlas-partman@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}
