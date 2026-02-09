service_project_id = "rbn-development"
binding_sa_key     = "passive-check-in-handler-staging"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-checkin-reminders-intake-staging"
      role       = "roles/pubsub.publisher"
    },
  },
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_passivecheckin",
    role        = "roles/secretmanager.secretAccessor"
  }
}


# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  passive-check-in-handler-staging = {
    service_account_name = "passive-check-in-handler-stg"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                     = "passive-check-in-handler-staging"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for passive-check-in-handler-staging"
    service_account                  = "passive-check-in-handler-stg@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    service_account_project_roles    = ["roles/logging.logWriter"]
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/passive-check-in-handler-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_passivecheckin/versions/6"
        "GCP_SECRET_NAME"  = "projects/rbn-development/secrets/staging_passivecheckin/versions/6"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/passive-check-in-lambda/passive-check-in-handler.zip"
      function_target          = "handler"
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
    name     = "passive-check-in-handler-staging-cf-stg-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "passive-check-in-handler-stg@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "passive-check-in-handler-staging"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "user-presence-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
