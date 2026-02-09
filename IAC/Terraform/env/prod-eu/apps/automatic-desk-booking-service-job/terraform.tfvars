service_project_id = "rahul-production-eu"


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
    secret_name = "prod_eu_federationreservation",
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
  "prod-eu-automatic-desk-booking-service-scheduler" = {
    name                  = "prod-eu-automatic-desk-booking-service-scheduler"
    region                = "europe-west3"
    target_service_name   = "automatic-desk-booking-scheduler-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 * * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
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
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/automatic-desk-booking-service/automatic-desk-booking-service-scheduler:production"
    cloud_run_deletion_protection = true
    container_command             = []
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_eu_federationreservation"
        secret = {
          secret_name = "prod_eu_federationreservation"
          items = [{
            path    = "prod_eu_federationreservation.json"
            version = "8"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_eu_federationreservation"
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
        value = "projects/rahul-production-eu/secrets/prod_eu_federationreservation/versions/8"
      },
      {
        name  = "NODE_ENV"
        value = "production"
      },
      {
        name  = "GQL_URL"
        value = "https://federation-gateway-internal.prod-eu.rahuldev.co/graphql"
      },
      {
        name  = "EVENT_TARGET"
        value = "automatic-desk-booking-service-queue-production"
      }
    ]
    exec = true
    labels = {
      environment = "prod-eu",
      region      = "eu-west3"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "auto-desk-book-schedule-jb-prd@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
  }
}
