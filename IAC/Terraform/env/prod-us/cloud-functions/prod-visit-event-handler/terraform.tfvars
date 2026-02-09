service_project_id = "rahul-production-us"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "visit-events-production" = {
    topic_name = "visit-events-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  prod-visit-event-handler = {
    service_account_name = "prod-visit-event-handler"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "visit-events-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "visit-events-production-dlq"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "visit-events-production"
      role       = "roles/pubsub.viewer"
    },
    "topic-publisher-04" = {
      topic_name = "visit-events-production-dlq"
      role       = "roles/pubsub.viewer"
    },
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "teams-app-bot-production-queue"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "visit-events-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-03" = {
      subscription_name = "teams-app-bot-production-queue"
      role              = "roles/pubsub.viewer"
    },
    "sub-listener-04" = {
      subscription_name = "visit-events-production-dlq-subscription"
      role              = "roles/pubsub.viewer"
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
    secret_name = "prod_us_federationvisit",
    role        = "roles/secretmanager.secretAccessor"
  }
}

secret_manager = {
  prod_us_federationvisit = {
    id = "prod_us_federationvisit"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

cloud_run_services = [
  {
    service_name                  = "prod-visit-event-handler"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for region-tenancy-user-prod"
    service_account               = "prod-visit-event-handler@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 1100 # TODO: Revert to original scaling: 0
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
      container_name  = "prod-visit-event-handler"
      container_image = "us-east4-docker.pkg.dev/rbn-development/cloud-run-source-deploy/prod-visit-event-handler:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_federationvisit/versions/latest"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/production-visit-event-handler/production-visit-event-handler.zip"
      function_target          = "handler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]


eventarc_triggers = [
  {
    location = "us-east4"
    name     = "prod-visit-event-handler-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-visit-event-handler@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-visit-event-handler"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "visit-events-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
