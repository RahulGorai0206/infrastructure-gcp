service_project_id = "rahul-production-us"

/******************************************
Details of IAM
*****************************************/

service_account_configs = {
  google-work-location-google-message-enricher-lambda-prod = {
    service_account_name = "google-message-enricher"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "production-us-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "production-work-location-google-message-enricher-queue"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Function
 *****************************************/


cloud_run_services = [
  {
    service_name                  = "google-work-location-google-msg-enricher-prod"
    location                      = "us-east4"
    node_version                  = "20.17.0"
    description                   = "Cloud Run Function (2nd Gen) for google-work-location-google-message-enricher-lambda-prod"
    service_account               = "google-message-enricher@rahul-production-us.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/google-work-location-google-message-enricher-lambda-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH"     = "projects/rahul-production-us/secrets/prod_us_googleworkinglocations/versions/latest"
        "ENVIRONMENT_PROVIDER" = "GCP"
        "GCP_PROJECT_ID"       = "rahul-production-us"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/google-work-location-google-message-enricher-lambda-production/google-work-location-google-message-enricher-lambda-production.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]


/******************************************
  Details of PubSub Topic
 *****************************************/

pubsub_config = {
  "production-work-location-google-message-enricher-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "production-work-location-google-message-enricher-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

/******************************************
  Details of Eventarc
 *****************************************/

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "google-work-location-google-msg-enricher-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "google-message-enricher@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "google-work-location-google-msg-enricher-prod"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-work-location-google-message-enricher-queue"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
