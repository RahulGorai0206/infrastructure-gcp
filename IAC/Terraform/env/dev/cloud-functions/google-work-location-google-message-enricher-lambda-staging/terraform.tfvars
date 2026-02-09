service_project_id = "rbn-development"

service_account_configs = {
  "google-work-location-google-message-enricher-lambda-staging" = {
    service_account_name = "google-message-enricher-cf-stg"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

# pubsub_iam_bindings = {
#   topic_bindings = {
#     "topic-publisher-01" = {
#       topic_name = "work-location-google-cal-subscriber-queue-staging"
#       role       = "roles/pubsub.publisher"
#     }
#   }
# }

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_googleworkinglocations",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run_services = [
  {
    service_name                     = "google-work-location-google-msg-enricher-cf-stg"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.17.0"
    description                      = "Cloud Run Function (2nd Gen) for google-work-location-google-message-enricher-lambda-staging"
    service_account                  = "google-message-enricher-cf-stg@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    invoker_iam_disabled             = true
    ingress                          = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "worker"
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
      image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/google-work-location-google-message-enricher-lambda-staging:v1.0.0"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/google-work-location-google-message-enricher-lambda-staging/google-work-location-google-message-enricher-lambda-staging.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]
