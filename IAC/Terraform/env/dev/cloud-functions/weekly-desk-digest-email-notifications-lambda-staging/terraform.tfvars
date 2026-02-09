service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "desk-digest-email-notification-staging" = {
    topic_name = "desk-digest-email-notification-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  weekly-desk-digest-email-notifications-cf-staging = {
    service_account_name = "digest-email-noti-cf-stg"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-digest-email-notification-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_federationreservation",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                     = "weekly-desk-digest-email-notifications-cf-stg"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for weekly-desk-digest-email-notifications-cf-staging"
    service_account                  = "digest-email-noti-cf-stg@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    ingress                          = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "web"
      env    = "dev"
      region = "us-east4"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }]
    }
    container = {
      container_name  = "web-server"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/weekly-desk-digest-email-notifications-cf-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "SECRET_MANAGER_PATH" = "projects/rbn-development/secrets/staging_federationreservation/versions/11"
      }
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/weekly-desk-digest-email-handler/weekly-desk-digest-email-handler.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

# ----------------------------------------------------
# EventArc ---
# ----------------------------------------------------

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "weekly-desk-digest-email-notifications-cf-stg-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "digest-email-noti-cf-stg@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "weekly-desk-digest-email-notifications-cf-stg"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "desk-digest-email-notification-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]

# ------------------------------------------------------------------
# Secret Manager configurations
# ------------------------------------------------------------------

secret_manager = {
  staging_federationreservation = {
    id = "staging_federationreservation"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}
