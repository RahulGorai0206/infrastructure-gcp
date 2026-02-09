service_project_id = "rahul-production-us"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  deliveries-service-event-handler-prod = {
    service_account_name = "del-svc-event-handler-prod"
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
    secret_name = "prod_us_deliveries-service-event-handler",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Function
 *****************************************/

cloud_run_services = [
  {
    service_name                  = "deliveries-service-event-handler-prod"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for deliveries-service-event-handler-prod"
    service_account               = "del-svc-event-handler-prod@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
    service_labels = {
      tier   = "web"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/deliveries-service-event-handler-prod:v2.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_deliveries-service-event-handler/versions/latest"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/deliveries-service-event-handler-production/deliveries-service-event-handler-production.zip"
      function_target          = "handler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]


/******************************************
  Details of Pub Sub
 *****************************************/

pubsub_config = {
  "deliveries-service-event-handler-production-queue" = {
    service_project_id = "rahul-production-us"
    topic_name         = "deliveries-service-event-handler-production-queue"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "deliveries-service-event-handler-production-dlq" = {
    topic_name = "deliveries-service-event-handler-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "deliveries-service-event-handler-production-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
}

/******************************************
  Details of Eventarc
 *****************************************/

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "deliveries-service-event-handler-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "del-svc-event-handler-prod@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "deliveries-service-event-handler-prod"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "deliveries-service-event-handler-production-queue"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
