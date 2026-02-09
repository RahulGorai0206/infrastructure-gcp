service_project_id = "rbn-development"
binding_sa_key     = "slack-app-event-listener-staging"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "slack-app-event-listener-staging" = {
    topic_name = "slack-app-event-listener-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}


# # ----------------------------------------------------
# # IAM ---
# # ----------------------------------------------------

service_account_configs = {
  slack-app-event-listener-staging = {
    service_account_name = "slack-app-event-listen-stag"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "slack-app-event-listener-staging-queue"
      role       = "roles/pubsub.publisher"
    }
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_slackappeventlistener",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# # ----------------------------------------------------
# # Cloud Function ---
# # ----------------------------------------------------

cloud_run_services = [
  {
    service_name                  = "slack-app-event-listener-staging"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for auto-desk-booking-scheduled-job-staging"
    service_account               = "slack-app-event-listen-stag@rbn-development.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/slack-app-event-listener-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_slackappeventlistener/versions/3"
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
      source_location = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/rahul-slack-app-event-listener/rahul-slack-app-event-listener.zip"
      function_target = "handler"
      base_image      = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
    }
  }
]

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "slack-app-event-listener-staging-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "slack-app-event-listen-stag@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "slack-app-event-listener-staging"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "visit-events-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
