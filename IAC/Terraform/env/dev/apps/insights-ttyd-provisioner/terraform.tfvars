service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "insights-ttyd-provisioner"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "insights-ttyd-provisioner",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------


service_account_configs = {
  insights-ttyd-provisioner = {
    service_account_name = "insights-ttyd-provisioner"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "insights-ttyd-provisioner",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-insights-ttyd-provisioner-us-east4" = {
    name                          = "insights-ttyd-provisioner-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "insights-ttyd-provisioner"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-ttyd-provisioner/insights-ttyd-provisioner:staging"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "insights-ttyd-provisioner"
        secret = {
          secret_name = "insights-ttyd-provisioner"
          items = [{
            path    = "insights-ttyd-provisioner.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-ttyd-provisioner"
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
      purpose     = "insights-ttyd-provisioner",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-ttyd-provisioner@rbn-development.iam.gserviceaccount.com"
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

secret_manager = {
  insights-ttyd-provisioner = {
    id = "insights-ttyd-provisioner"
    labels = {
      environment = "dev"
    }
  }
}
