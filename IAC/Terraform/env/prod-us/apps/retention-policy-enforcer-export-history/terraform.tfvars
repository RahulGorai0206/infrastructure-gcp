service_project_id = "rahul-production-us"

/******************************************
  Details of Service Account
*******************************************/

service_account_configs = {
  retention-policy-enforcer-export-history = {
    service_account_name = "retention-policy-history-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-production",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_02" = {
    secret_name = "prod_us_retention-policy-enforcer-export-history-cron-prod-us",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run_jobs = {
  "retention-policy-enforcer-export-history-job" = {
    name                          = "retention-policy-enforcer-export-history-job"
    datadog_service_name          = "retention-policy-enforcer-export-history-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-retention-policy-enforcer-export-history-gar/retention-policy-enforcer-export-history:production"
    cloud_run_deletion_protection = false
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-production"
        secret = {
          secret_name = "prod_aws_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-production"
          items = [
            {
              path    = "prod_aws_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-production.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "prod_us_retention-policy-enforcer-export-history-cron-prod-us"
        secret = {
          secret_name = "prod_us_retention-policy-enforcer-export-history-cron-prod-us"
          items = [
            {
              path    = "prod_us_retention-policy-enforcer-export-history-cron-prod-us.json"
              version = "latest"
            }
          ]
        }
      }
    ]

    volume_mounts = [
      {
        name       = "prod_aws_retention-policy-enforcer-export-history_cron_retention-policy-enforcer-export-history-production"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_retention-policy-enforcer-export-history-cron-prod-us"
        mount_path = "/etc/env-secrets.d/20_secrets"
      }
    ]

    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]

    exec = true
    labels = {
      environment = "prod-us",
      region      = "us-east4"
    }

    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "retention-policy-history-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}

/******************************************
  Details of Scheduler Jobs
*******************************************/

scheduler_jobs = {
  "retention-policy-enforcer-export-history-job" = {
    name                  = "retention-policy-enforcer-export-history-scheduler"
    region                = "us-east4"
    target_service_name   = "retention-policy-enforcer-export-history-job"
    description           = "Triggers the invoice processing service every minute"
    schedule              = "*/30 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}
