service_project_id = "rbn-development"


/******************************************
  Details of IAM resources
 *****************************************/
service_account_configs = {
  auto-desk-book-schedule-jb-stg = {
    service_account_name = "auto-desk-book-schedule-jb-stg"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_federationreservation",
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
  "dev-automatic-desk-booking-service-scheduler" = {
    name                  = "dev-automatic-desk-booking-service-scheduler"
    region                = "us-east4"
    target_service_name   = "dev-automatic-desk-booking-scheduler-us-east4-cr-jb"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 * * * *"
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
  "dev-automatic-desk-booking-scheduler-us-east4-cr-jb" = {
    name                          = "dev-automatic-desk-booking-scheduler-us-east4-cr-jb"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "automatic-desk-booking-service-scheduler-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/automatic-desk-booking-service/automatic-desk-booking-service-scheduler:dev"
    cloud_run_deletion_protection = true
    container_command             = []
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_federationreservation"
        secret = {
          secret_name = "staging_federationreservation"
          items = [{
            path    = "staging_federationreservation.json"
            version = "11"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_federationreservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      },
      {
        name  = "PARAM_STORE_PATH"
        value = "projects/rbn-development/secrets/staging_federationreservation/versions/11"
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
    service_account_email = "auto-desk-book-schedule-jb-stg@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}
