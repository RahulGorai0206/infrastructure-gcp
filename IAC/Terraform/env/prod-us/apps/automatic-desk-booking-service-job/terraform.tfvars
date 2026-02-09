service_project_id = "rahul-production-us"


/******************************************
  Details of IAM resources
 *****************************************/
service_account_configs = {
  auto-desk-book-schedule-jb-prd = {
    service_account_name = "auto-desk-book-schedule-jb-prd"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_federationreservation",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}



# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "prod-us-automatic-desk-booking-service-scheduler" = {
    name                  = "prod-us-automatic-desk-booking-service-scheduler"
    region                = "us-east4"
    target_service_name   = "automatic-desk-booking-scheduler-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}


# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "automatic-desk-booking-scheduler-job" = {
    name                          = "automatic-desk-booking-scheduler-job"
    datadog_service_name          = "automatic-desk-booking-service-scheduler-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/automatic-desk-booking-service/automatic-desk-booking-service-scheduler:production"
    cloud_run_deletion_protection = false
    container_command             = []
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_us_federationreservation"
        secret = {
          secret_name = "prod_us_federationreservation"
          items = [{
            path    = "prod_us_federationreservation.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_us_federationreservation"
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
        value = "projects/rahul-production-us/secrets/prod_us_federationreservation/versions/latest"
      },
      {
        name  = "NODE_ENV"
        value = "production"
      },
      {
        name  = "GQL_URL"
        value = "https://federation-gateway-internal.prod-us.rahuldev.co/graphql"
      },
      {
        name  = "EVENT_TARGET"
        value = "automatic-desk-booking-service-queue-production"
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
    service_account_email = "auto-desk-book-schedule-jb-prd@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "2700s"
  }
}
