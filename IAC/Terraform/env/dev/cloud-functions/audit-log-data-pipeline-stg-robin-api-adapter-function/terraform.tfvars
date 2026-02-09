service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "audit-log-data-pipeline-staging-rahul-api-adapter-queue" = {
    topic_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    # pull_subscriptions = [
    #   {
    #     name                         = "audit-log-data-pipeline-staging-rahul-api-adapter-subscription"
    #     ack_deadline_seconds         = 10
    #     enable_exactly_once_delivery = true
    #     dead_letter_topic            = "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq"
    #     maximum_backoff              = "600s"
    #     minimum_backoff              = "10s"
    #   },
    # ]
  },
  "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq" = {
    topic_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "audit-log-data-pipeline-staging-ingestion-queue"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    # "sub-listener-01" = {
    #   subscription_name = "audit-log-data-pipeline-staging-rahul-api-adapter-subscription"
    #   role              = "roles/pubsub.subscriber"
    # }
    "sub-listener-02" = {
      subscription_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  audit-log-data-pipeline-stg-rahul-api-adapter-function = {
    service_account_name = "pipeline-stg-rahul-api-adapter"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                     = "audit-log-data-pipeline-stg-rahul-api-adapter-cf"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.17.0"
    description                      = "Cloud Run Function (2nd Gen) for audit-log-data-pipeline-stg-rahul-api-adapter-function"
    service_account                  = "pipeline-stg-rahul-api-adapter@rbn-development.iam.gserviceaccount.com"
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
      container_name  = "web-server"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/audit-log-data-pipeline-stg-rahul-api-adapter-function:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_audit-log-data-pipeline/versions/4"
        "GCP_SECRET_NAME"  = "projects/rbn-development/secrets/staging_audit-log-data-pipeline/versions/4"
        "NODE_ENV"         = "staging"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/audit-log-data-pipeline-staging-rahul-api-adapter-function/audit-log-data-pipeline-staging-rahul-api-adapter-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

# ----------------------------------------------------
# EventArc ---
# ----------------------------------------------------

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "audit-log-data-pipeline-stg-rahul-api-adapter-cf-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "pipeline-stg-rahul-api-adapter@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "audit-log-data-pipeline-stg-rahul-api-adapter-cf"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "audit-log-data-pipeline-staging-rahul-api-adapter-queue"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
