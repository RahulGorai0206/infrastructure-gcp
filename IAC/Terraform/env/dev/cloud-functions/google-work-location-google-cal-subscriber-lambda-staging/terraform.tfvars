service_project_id = "rbn-development"

service_account_configs = {
  "google-work-location-google-cal-subscriber-lambda-staging" = {
    service_account_name = "google-cal-subscriber-cf-stg"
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
      topic_name = "work-location-google-cal-subscriber-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "dev-google-work-location-rahul-writer-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "dev-google-work-location-google-writer-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-04" = {
      topic_name = "dev-google-work-location-working-loc-merger-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-05" = {
      topic_name = "dev-google-work-location-google-writer-queue-staging"
      role       = "roles/pubsub.publisher"
    },
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_googleworkinglocations",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_config = {
  "google-work-location-google-cal-subscriber-lambda-staging" = {
    topic_name = "work-location-google-cal-subscriber-queue-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

cloud_run_services = [
  {
    service_name                     = "google-work-location-google-cal-subscriber-cf-stg"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for google-work-location-google-cal-subscriber-lambda-staging"
    service_account                  = "google-cal-subscriber-cf-stg@rbn-development.iam.gserviceaccount.com"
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
      name  = "web-server"
      image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/google-work-location-google-cal-subscriber-lambda-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_googleworkinglocations/versions/10"
      }
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
      startup_probe = {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket = {
          port = 8080
        }
      }
    }
    build_config = {
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/google-work-location-google-cal-subscriber-lambda-staging/google-work-location-google-cal-subscriber-lambda-staging.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "google-work-location-google-cal-subscriber-cf-stg-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "google-cal-subscriber-cf-stg@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "google-work-location-google-cal-subscriber-cf-stg"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "work-location-google-cal-subscriber-queue-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
