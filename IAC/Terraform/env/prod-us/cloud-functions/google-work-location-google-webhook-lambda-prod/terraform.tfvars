service_project_id = "rahul-production-us"

/******************************************
 Details of Pub/Sub
*****************************************/

pubsub_config = {
  "google-work-location-google-webhook-lambda-production" = {
    topic_name = "production-google-work-location-google-webhook-lambda"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "production-google-work-location-google-webhook-lambda"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "production-google-work-location-google-webhook-lambda-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "google-work-location-google-webhook-lambda-production-dlq" = {
    topic_name = "production-google-work-location-google-webhook-lambda-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "production-google-work-location-google-webhook-lamdba-dlq" // A subscription to pull failed messages
      }
    ]
  }
}

/******************************************
Details of IAM
 *****************************************/

service_account_configs = {
  google-work-location-google-webhook-lambda-prod = {
    service_account_name = "work-loc-google-webhook-prod"
  }
}

secret_iam_configs = ["prod_us_googleworkinglocations"]
topic_iam_configs  = ["production-google-work-location-google-webhook-lambda", "production-google-work-location-google-webhook-lambda-dlq"]
gcs_iam_configs    = ["production-us-cloud-function-source-us-east4-gcs"]

/******************************************
  Details of Cloud Function
*****************************************/

cloud_run_services = [
  {
    service_name                  = "google-work-location-google-webhook-prod"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for google-work-location-google-webhook-lambda-prod"
    service_account               = "work-loc-google-webhook-prod@rahul-production-us.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/google-work-location-google-webhook-lambda-prod:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_googleworkinglocations/versions/latest"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/google-work-location-google-webhook-lambda-production/google-work-location-google-webhook-lambda-production.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

/******************************************
 Details of Eventarc
*****************************************/


eventarc_triggers = [
  {
    location = "us-east4"
    name     = "google-work-location-google-webhook-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "work-loc-google-webhook-prod@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "google-work-location-google-webhook-prod"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-google-work-location-google-webhook-lambda"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
