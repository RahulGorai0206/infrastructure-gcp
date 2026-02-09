# ----------------------------------------------------
# Google Manager certs ---
# ----------------------------------------------------
service_project_id = "rbn-development"

repo = {
  dev-us-east4-badge-presence-collector-athena-gar = {
    repo_name   = "dev-us-east4-badge-presence-collector-athena-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "badge-presence-collector-athena",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  badge-presence-collector-athena = {
    service_account_name = "badge-pre-collector-athena"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_badge-presence-collector-athena_cron_badge-presence-collector-athena",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-badge-presence-collector-athena-us-east4" = {
    name                  = "dev-badge-presence-collector-athena-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-badge-presence-collector-athena-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 0 29 2 *"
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
  "dev-badge-presence-collector-athena-us-east4" = {
    name                          = "dev-badge-presence-collector-athena-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "badge-presence-collector-athena"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-athena-gar/badge-presence-collector-athena:dev"
    cloud_run_deletion_protection = true
    volume_mounts = [
      {
        name       = "staging_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        mount_path = "/etc/env-secrets.d/01_secrets"
      }
    ]
    volumes = [
      {
        name = "staging_badge-presence-collector-athena_cron_badge-presence-collector-athena"
        secret = {
          secret_name = "staging_badge-presence-collector-athena_cron_badge-presence-collector-athena"
          items = [
            {
              path    = "01_secrets"
              version = "9"
            },
          ]
        }
      }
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
    service_account_email = "badge-pre-collector-athena@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}
