/******************************************
  Project Configuration
*******************************************/

service_project_id = "rahul-production-eu"
host_project_id    = "rahul-management"


/******************************************
  Service Account Configurations
*******************************************/

service_account_configs = {
  insights-pipeline-orchestrator = {
    service_account_name = "insights-pipeline-orchestrator"
  }

  insights-raw-data-loader = {
    service_account_name = "insights-raw-data-loader"
  }

  insights-dbt = {
    service_account_name = "insights-dbt"
  }

  insights-cascade-handler = {
    service_account_name = "insights-cascade-handler"
  }
}

secret_iam_bindings = {
  "insights-pipeline-orchestrator" = {
    secret_name         = "insights-pipeline-orchestrator",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-pipeline-orchestrator"
  },
  "insights-pipeline-orchestrator_datadog" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-pipeline-orchestrator"
  },
  "insights-raw-data-loader" = {
    secret_name         = "insights-raw-data-loader",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-raw-data-loader"
  },
  "insights-raw-data-loader_datadog" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-raw-data-loader"
  },
  "insights-dbt" = {
    secret_name         = "insights-dbt",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-dbt"
  },
  "insights-dbt_datadog" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-dbt"
  },
  "insights-cascade-handler" = {
    secret_name         = "insights-cascade-handler",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-cascade-handler"
  },
  "insights-cascade-handler_datadog" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights-cascade-handler"
  },
}

/******************************************
  Cloud Run Job IAM Permissions
*******************************************/

cloud_run_job_iam_bindings = {
  "orchestrator_can_use_raw_loader" = {
    service_account_key = "insights-pipeline-orchestrator",
    target_job_key      = "insights-raw-data-loader-job",
    role                = "roles/run.jobsExecutorWithOverrides"
  },
  "orchestrator_can_view_itself" = {
    service_account_key = "insights-pipeline-orchestrator",
    target_job_key      = "insights-dbt-job",
    role                = "roles/run.jobsExecutorWithOverrides"
  },
  "orchestrator_can_execute_cascade_handler" = {
    service_account_key = "insights-pipeline-orchestrator",
    target_job_key      = "insights-cascade-handler-job",
    role                = "roles/run.jobsExecutorWithOverrides"
  },
  "orchestrator_can_use_cascade_handler" = {
    service_account_key = "insights-pipeline-orchestrator",
    target_job_key      = "insights-cascade-handler-job",
    role                = "roles/run.developer"
  },
  "orchestrator_can_use_dbt" = {
    service_account_key = "insights-pipeline-orchestrator",
    target_job_key      = "insights-dbt-job",
    role                = "roles/run.developer"
  }
}

storage_bucket_iam_bindings = {
  "raw_loader_can_read_exports" = {
    service_account_key = "insights-raw-data-loader",
    bucket_name         = "insights-cloudsql-exports-prod-eu",
    role                = "roles/storage.objectViewer"
  }
}

/******************************************
  Cloud Run Jobs Configuration
*******************************************/

cloud_run_jobs = {
  # ELT Pipeline Orchestrator Job
  insights-pipeline-orchestrator-job = {
    name                          = "insights-pipeline-orchestrator-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline-orchestrator:prod-eu"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volumes = [
      {
        name = "insights-pipeline-orchestrator"
        secret = {
          secret_name = "insights-pipeline-orchestrator"
          items = [{
            path    = "insights-pipeline-orchestrator.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-pipeline-orchestrator"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    exec = true
    labels = {
      environment = "prod-eu"
      region      = "europe-west3"
      purpose     = "insights-pipeline-orchestrator"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "2Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-pipeline-orchestrator@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "43200s" # 12 hours
  }

  # Raw Data Loader Job
  insights-raw-data-loader-job = {
    name                          = "insights-raw-data-loader-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline:prod-eu"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volumes = [
      {
        name = "insights-raw-data-loader"
        secret = {
          secret_name = "insights-raw-data-loader"
          items = [{
            path    = "insights-raw-data-loader.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-raw-data-loader"
        mount_path = "/etc/env-secrets.d/50_secrets"
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    exec = true
    labels = {
      environment = "prod-eu"
      region      = "europe-west3"
      purpose     = "insights-raw-data-loader"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "1Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-raw-data-loader@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "7200s" # 2 hours
  }

  # DBT Job
  insights-dbt-job = {
    name                          = "insights-dbt-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline:prod-eu"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volumes = [
      {
        name = "insights-dbt"
        secret = {
          secret_name = "insights-dbt"
          items = [{
            path    = "insights-dbt.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-dbt"
        mount_path = "/etc/env-secrets.d/30_secrets"
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    exec = true
    labels = {
      environment = "prod-eu"
      region      = "europe-west3"
      purpose     = "insights-dbt"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "2Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-dbt@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "28800s" # 8 hours
  }

  # Cascade Handler Job
  insights-cascade-handler-job = {
    name                          = "insights-cascade-handler-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-cascade-handler:prod-eu"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volumes = [
      {
        name = "insights-cascade-handler"
        secret = {
          secret_name = "insights-cascade-handler"
          items = [{
            path    = "insights-cascade-handler.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "insights-cascade-handler"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    exec = true
    labels = {
      environment = "prod-eu"
      region      = "europe-west3"
      purpose     = "insights-cascade-handler"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "4Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-cascade-handler@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "28800s" # 8 hours
  }
}

/******************************************
  Cloud Scheduler Jobs Configuration
*******************************************/

scheduler_jobs = {
  insights-pipeline-orchestrator-job = {
    name                  = "insights-pipeline-orchestrator-scheduler"
    region                = "europe-west3"
    target_service_name   = "insights-pipeline-orchestrator-job"
    description           = "Scheduler for insights ELT pipeline orchestrator - runs at 7:00 AM, 3:00 PM, and 11:00 PM EST"
    schedule              = "0 7,15,23 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
    attempt_deadline      = "360s"
    retry_count           = 3
    http_body             = "{}"
  }
}

/******************************************
  Secret Manager Configurations
*******************************************/

secret_manager = {
  insights-pipeline-orchestrator = {
    id = "insights-pipeline-orchestrator"
    labels = {
      environment = "prod-eu"
    }
  },
  insights-raw-data-loader = {
    id = "insights-raw-data-loader"
    labels = {
      environment = "prod-eu"
    }
  },
  insights-dbt = {
    id = "insights-dbt"
    labels = {
      environment = "prod-eu"
    }
  },
  insights-cascade-handler = {
    id = "insights-cascade-handler"
    labels = {
      environment = "prod-eu"
    }
  }
}
