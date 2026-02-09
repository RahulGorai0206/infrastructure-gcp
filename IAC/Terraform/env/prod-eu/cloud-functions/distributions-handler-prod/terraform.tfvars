service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  distributions-handler-prod = {
    service_account_name = "distributions-handler-prod"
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
      topic_name = "distributions-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_distributionshandler",
    role        = "roles/secretmanager.secretAccessor"
  }
}


/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "distributions-production" = {
    topic_name = "distributions-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  }
}

/******************************************
  Details of Cloud Function
 *****************************************/

cloud_run_services = [
  {
    service_name                  = "distributions-handler-prod"
    location                      = "europe-west3"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for distributions-handler-prod"
    service_account               = "distributions-handler-prod@rahul-production-eu.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/distributions-handler-prod:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-eu/secrets/prod_eu_distributionshandler/versions/3"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-eu-cloud-function-source-eu-west3-gcs/prod-zips/distributions-handler-production/distributions-handler-production.zip"
      function_target          = "handler"
      base_image               = "europe-west3-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" #"us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

/******************************************
  Details of Eventarc
 *****************************************/

eventarc_triggers = [
  {
    location = "europe-west3"
    name     = "distributions-handler-prod-trigger-01"
    labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    service_account_email   = "distributions-handler-prod@rahul-production-eu.iam.gserviceaccount.com"
    destination_run_service = "distributions-handler-prod"
    destination_run_region  = "europe-west3"
    destination_run_path    = "/"
    pubsub_topic_name       = "distributions-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
