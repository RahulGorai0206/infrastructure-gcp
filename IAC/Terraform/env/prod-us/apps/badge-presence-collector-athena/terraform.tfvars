# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id = "rahul-production-us"


service_account_configs = {
  badge-presence-collector-athena = {
    service_account_name = "badge-pre-collector-athena"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_badge-presence-collector-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_aws_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_us_badge-presence-collector-athena_cron_badge-presence-collector-athena",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_06" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_07" = {
    secret_name = "prod_aws_badge-presence-collector-athena_cron_badge-presence-collector-athena",
    role        = "roles/secretmanager.secretAccessor"
  }
}


# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "prod-us-badge-presence-collector-athena-us-east4" = {
    name                  = "prod-us-badge-presence-collector-athena-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "prod-us-badge-presence-collector-athena-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/5 * * * *"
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
  "prod-us-badge-presence-collector-athena-us-east4" = {
    name                          = "prod-us-badge-presence-collector-athena-us-east4-cr-job"
    datadog_service_name          = "badge-presence-collector-athena"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-athena-gar/badge-presence-collector-athena:production"
    cloud_run_deletion_protection = false
    volume_mounts = [
      {
        name       = "prod_aws_badge-presence-collector-web"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_aws_badge-presence-collector-worker"
        mount_path = "/etc/env-secrets.d/02_secrets"
      },
      {
        name       = "prod_aws_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        mount_path = "/etc/env-secrets.d/03_secrets"
      },
      {
        name       = "prod_us_badge-presence-collector-web"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_badge-presence-collector-worker"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        mount_path = "/etc/env-secrets.d/40_secrets"
      }
    ]
    volumes = [
      {
        name = "prod_aws_badge-presence-collector-web"
        secret = {
          secret_name = "prod_aws_badge-presence-collector-web"
          items = [
            {
              path    = "prod_aws_badge-presence-collector-web.json"
              version = "latest"
            },
          ]
        }
      },
      {
        name = "prod_aws_badge-presence-collector-worker"
        secret = {
          secret_name = "prod_aws_badge-presence-collector-worker"
          items = [
            {
              path    = "prod_aws_badge-presence-collector-worker.json"
              version = "latest"
            },
          ]
        }
      },
      {
        name = "prod_aws_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        secret = {
          secret_name = "prod_aws_badge-presence-collector-athena_cron_badge-presence-collector-athena"
          items = [
            {
              path    = "prod_aws_badge-presence-collector-athena_cron_badge-presence-collector-athena.json"
              version = "latest"
            },
          ]
        }
      },
      {
        name = "prod_us_badge-presence-collector-web"
        secret = {
          secret_name = "prod_us_badge-presence-collector-web"
          items = [
            {
              path    = "prod_us_badge-presence-collector-web.json"
              version = "latest"
            },
          ]
        }
      },
      {
        name = "prod_us_badge-presence-collector-worker"
        secret = {
          secret_name = "prod_us_badge-presence-collector-worker"
          items = [
            {
              path    = "prod_us_badge-presence-collector-worker.json"
              version = "latest"
            },
          ]
        }
      },
      {
        name = "prod_us_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        secret = {
          secret_name = "prod_us_badge-presence-collector-athena_cron_badge-presence-collector-athena"
          items = [
            {
              path    = "prod_us_badge-presence-collector-athena_cron_badge-presence-collector-athena.json"
              version = "latest"
            },
          ]
        }
      }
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
    max_retries           = 3
    parallelism           = 1
    service_account_email = "badge-pre-collector-athena@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}
