/******************************************
  Project Configuration
*******************************************/

service_project_id = "rbn-development"
host_project_id    = "rahul-management"

/******************************************
  Shared Insights Artifact Registry
*******************************************/

repo = {
  insights_pipeline = {
    repo_name   = "insights-pipeline-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "Shared artifact registry for insights pipeline services"
    labels = {
      environment = "dev"
      purpose     = "insights-pipeline"
      region      = "us-east4"
    }
  }
}

/******************************************
  Service Account Configurations
*******************************************/

service_account_configs = {
  insights_elt_pipeline_orchestrator = {
    service_account_name = "insights-pipeline-orchestrator"
  }

  insights_raw_data_loader = {
    service_account_name = "insights-raw-data-loader"
  }

  insights_dbt = {
    service_account_name = "insights-dbt"
  }

  insights_cascade_handler = {
    service_account_name = "insights-cascade-handler"
  }
}

secret_iam_bindings = {
  insights_elt_pipeline_orchestrator = {
    secret_name         = "insights-pipeline-orchestrator",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_elt_pipeline_orchestrator"
  },
  insights_raw_data_loader = {
    secret_name         = "insights-raw-data-loader",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_raw_data_loader"
  },
  insights_dbt = {
    secret_name         = "insights-dbt",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_dbt"
  },
  insights_cascade_handler = {
    secret_name         = "insights-cascade-handler",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_cascade_handler"
  },
  insights_elt_pipeline_orchestrator_datadog = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_elt_pipeline_orchestrator"
  },
  insights_raw_data_loader_datadog = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_raw_data_loader"
  },
  insights_dbt_datadog = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_dbt"
  },
  insights_cascade_handler_datadog = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "insights_cascade_handler"
  },
}

/******************************************
  Cloud Run Job IAM Permissions
*******************************************/

cloud_run_job_iam_bindings = {
  "orchestrator_can_execute_raw_loader" = {
    service_account_key = "insights_elt_pipeline_orchestrator",
    target_job_key      = "insights_raw_data_loader",
    role                = "roles/run.jobsExecutorWithOverrides"
  }
  "orchestrator_can_execute_dbt" = {
    service_account_key = "insights_elt_pipeline_orchestrator",
    target_job_key      = "insights_dbt",
    role                = "roles/run.jobsExecutorWithOverrides"
  }
  "orchestrator_can_execute_cascade_handler" = {
    service_account_key = "insights_elt_pipeline_orchestrator",
    target_job_key      = "insights_cascade_handler",
    role                = "roles/run.jobsExecutorWithOverrides"
  }
}

storage_bucket_iam_bindings = {
  "raw_loader_can_read_exports" = {
    service_account_key = "insights_raw_data_loader",
    bucket_name         = "insights-cloudsql-exports-dev",
    role                = "roles/storage.objectViewer"
  }
}


/******************************************
  Cloud Run Jobs Configuration
*******************************************/

cloud_run_jobs = {
  # ELT Pipeline Orchestrator Job
  insights_pipeline_orchestrator = {
    name                          = "insights-pipeline-orchestrator"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline-orchestrator:staging"
    cloud_run_deletion_protection = true
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "us-east4"
      },
      {
        name  = "ENVIRONMENT"
        value = "staging"
      },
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
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    exec = true
    labels = {
      environment = "dev"
      region      = "us-east4"
      purpose     = "insights-pipeline-orchestrator"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "2Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-pipeline-orchestrator@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "43200s" # 12 hours
  }

  # Raw Data Loader Job
  insights_raw_data_loader = {
    name                          = "insights-raw-data-loader"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline:staging"
    cloud_run_deletion_protection = false
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "us-east4"
      },
      {
        name  = "ENVIRONMENT"
        value = "staging"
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
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    exec = true
    labels = {
      environment = "dev"
      region      = "us-east4"
      purpose     = "insights-raw-data-loader"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "1Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-raw-data-loader@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "7200s" # 2 hours
  }

  # DBT Job
  insights_dbt = {
    name                          = "insights-dbt"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-pipeline:staging"
    cloud_run_deletion_protection = false
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "us-east4"
      },
      {
        name  = "ENVIRONMENT"
        value = "staging"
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
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    exec = true
    labels = {
      environment = "dev"
      region      = "us-east4"
      purpose     = "insights-dbt"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "2Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-dbt@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "28800s" # 8 hours
  }

  # Cascade Handler Job
  insights_cascade_handler = {
    name                          = "insights-cascade-handler"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/insights-pipeline-gar/insights-cascade-handler:staging"
    cloud_run_deletion_protection = false
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "REGION"
        value = "us-east4"
      },
      {
        name  = "ENVIRONMENT"
        value = "staging"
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
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    exec = true
    labels = {
      environment = "dev"
      region      = "us-east4"
      purpose     = "insights-cascade-handler"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "2000m"
      memory = "2Gi"
    }
    max_retries           = 0
    parallelism           = 1
    service_account_email = "insights-cascade-handler@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "28800s" # 8 hours
  }
}

/******************************************
  Cloud Scheduler Jobs Configuration
*******************************************/

scheduler_jobs = {
  insights_pipeline_orchestrator_scheduler = {
    name                  = "insights-pipeline-orchestrator-scheduler"
    region                = "us-east4"
    target_service_name   = "insights_pipeline_orchestrator"
    description           = "Scheduler for insights ELT pipeline orchestrator - runs every morning at 7:00 AM ET"
    schedule              = "0 7 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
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
      environment = "dev"
    }
  },
  insights-raw-data-loader = {
    id = "insights-raw-data-loader"
    labels = {
      environment = "dev"
    }
  },
  insights-dbt = {
    id = "insights-dbt"
    labels = {
      environment = "dev"
    }
  },
  insights-cascade-handler = {
    id = "insights-cascade-handler"
    labels = {
      environment = "dev"
    }
  }
}
