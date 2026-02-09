service_project_id = "rahul-production-eu"
binding_sa_key     = "passive-check-in-handler-prod"

# ----------------------------------------------------
# PubSub ---
# ----------------------------------------------------

pubsub_config = {
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "desk-checkin-reminders-intake-production"
      role       = "roles/pubsub.publisher"
    },
  },
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "production-eu-cloud-function-source-eu-west3-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_passivecheckinlambda",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  passive-check-in-handler-prod = {
    service_account_name = "passive-check-in-handler-prod"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                  = "passive-check-in-handler-prod"
    location                      = "europe-west3"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for passive-check-in-handler-prod"
    service_account               = "passive-check-in-handler-prod@rahul-production-eu.iam.gserviceaccount.com"
    create_service_account        = false
    service_account_project_roles = ["roles/logging.logWriter"]
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "web"
      env    = "prod-eu"
      region = "eu-west3"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }]
    }
    container = {
      container_name  = "web-server"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/passive-check-in-handler-prod:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-eu/secrets/prod_eu_passivecheckinlambda/versions/6"
        "GCP_SECRET_NAME"  = "projects/rahul-production-eu/secrets/prod_eu_passivecheckinlambda/versions/6"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-eu-cloud-function-source-eu-west3-gcs/prod-zips/passive-check-in-lambda/passive-check-in-handler.zip"
      function_target          = "handler"
      base_image               = "europe-west3-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

# ----------------------------------------------------
# EventArc ---
# ----------------------------------------------------

eventarc_triggers = [
  {
    location = "europe-west3"
    name     = "passive-check-in-handler-prod-trigger-01"
    labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    service_account_email   = "passive-check-in-handler-prod@rahul-production-eu.iam.gserviceaccount.com"
    destination_run_service = "passive-check-in-handler-prod"
    destination_run_region  = "europe-west3"
    destination_run_path    = "/"
    pubsub_topic_name       = "user-presence-production" //topic present in 'federation-presence' app
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
