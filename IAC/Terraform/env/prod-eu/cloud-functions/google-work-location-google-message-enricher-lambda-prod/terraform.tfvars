service_project_id = "rahul-production-eu"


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
    bucket = "production-eu-cloud-function-source-eu-west3-gcs",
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
    secret_name = "prod_eu_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Function
 *****************************************/


cloud_run_services = [
  {
    service_name                  = "google-work-location-google-msg-enricher-prod"
    location                      = "europe-west3"
    node_version                  = "20.17.0"
    description                   = "Cloud Run Function (2nd Gen) for google-work-location-google-message-enricher-lambda-prod"
    service_account               = "google-message-enricher@rahul-production-eu.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "worker"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/google-work-location-google-message-enricher-lambda-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH"     = "projects/rahul-production-eu/secrets/prod_eu_googleworkinglocations/versions/2"
        "ENVIRONMENT_PROVIDER" = "GCP"
        "GCP_PROJECT_ID"       = "rahul-production-eu"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-eu-cloud-function-source-eu-west3-gcs/prod-zips/google-work-location-google-message-enricher-lambda-production/google-work-location-google-message-enricher-lambda-production.zip"
      function_target          = "gcpHandler"
      base_image               = "europe-west3-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]


/******************************************
  Details of PubSub Topic
 *****************************************/

pubsub_config = {
  "production-work-location-google-message-enricher-queue" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "production-work-location-google-message-enricher-queue"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  }
}

/******************************************
  Details of Eventarc
 *****************************************/

eventarc_triggers = [
  {
    location = "europe-west3"
    name     = "google-work-location-google-msg-enricher-prod-trigger-01"
    labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    service_account_email   = "google-message-enricher@rahul-production-eu.iam.gserviceaccount.com"
    destination_run_service = "google-work-location-google-msg-enricher-prod"
    destination_run_region  = "europe-west3"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-work-location-google-message-enricher-queue"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
