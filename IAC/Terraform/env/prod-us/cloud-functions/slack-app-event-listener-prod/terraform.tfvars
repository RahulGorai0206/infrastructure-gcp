service_project_id = "rahul-production-us"
binding_sa_key     = "slack-app-event-listener-prod"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "slack-app-event-listener-production" = {
    topic_name = "slack-app-event-listener-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}


# # ----------------------------------------------------
# # IAM ---
# # ----------------------------------------------------

service_account_configs = {
  slack-app-event-listener-prod = {
    service_account_name = "slack-app-event-listen-prod"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "slack-app-event-listener-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "production-us-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_slackappeventlistener",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# # ----------------------------------------------------
# # Cloud Function ---
# # ----------------------------------------------------

cloud_run_services = [
  {
    service_name                  = "slack-app-event-listener-prod"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for auto-desk-booking-scheduled-job-prod"
    service_account               = "slack-app-event-listen-prod@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
    service_labels = {
      tier   = "worker"
      env    = "prod-us"
      region = "us-east4"
    }
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }]
    }
    container = {
      container_name  = "web-server"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/slack-app-event-listener-prod:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_slackappeventlistener/versions/latest"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/rahul-slack-app-event-listener/rahul-slack-app-event-listener.zip"
      function_target = "handler"
      base_image      = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
    }
  }
]

/******************************************
  Details of EventArc
*******************************************/

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "slack-app-event-listener-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "slack-app-event-listen-prod@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "slack-app-event-listener-prod"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "slack-app-event-listener-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
