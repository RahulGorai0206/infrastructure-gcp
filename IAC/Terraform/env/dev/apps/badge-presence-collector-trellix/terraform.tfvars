service_project_id = "rbn-development"


repo = {
  dev-us-east4-badge-presence-collector-trellix-gar = {
    repo_name   = "dev-us-east4-badge-presence-collector-trellix-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "badge-presence-collector-trellix",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  badge-presence-collector-trellix = {
    service_account_name = "badge-pre-collector-trellix"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_badge-presence-collector-trellix_cron_badge-presence-collector-trellix",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-trellix-bucket",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-trellix-bucket",
    role   = "roles/storage.bucketViewer"
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-badge-presence-collector-trellix-us-east4" = {
    name                  = "dev-badge-presence-collector-trellix-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-badge-presence-collector-trellix-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/5 * * * *"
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
  "dev-badge-presence-collector-trellix-us-east4" = {
    name                          = "dev-badge-presence-collector-trellix-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "badge-presence-collector-trellix"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-trellix-gar/badge-presence-collector-trellix:dev"
    cloud_run_deletion_protection = true
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volume_mounts = [
      {
        name       = "staging_badge-presence-collector-trellix_cron_badge-presence-collector-trellix"
        mount_path = "/etc/env-secrets.d/01_secrets"
      }
    ]
    volumes = [
      {
        name = "staging_badge-presence-collector-trellix_cron_badge-presence-collector-trellix"
        secret = {
          secret_name = "staging_badge-presence-collector-trellix_cron_badge-presence-collector-trellix"
          items = [
            {
              path    = "01_secrets"
              version = "8"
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
    service_account_email = "badge-pre-collector-trellix@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  rahul-trellix-bucket = {
    app_name           = "gcp-rahul-trellix-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "rahul-trellix-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  }
}
