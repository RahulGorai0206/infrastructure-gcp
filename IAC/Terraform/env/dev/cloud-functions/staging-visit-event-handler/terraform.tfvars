service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "visit-events-staging" = {
    topic_name = "visit-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  staging-visit-event-handler = {
    service_account_name = "staging-visit-event-handler"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "visit-events-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "visit-events-staging"
      role       = "roles/pubsub.viewer"
    },
  },
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_federationvisit",
    role        = "roles/secretmanager.secretAccessor"
  }
}

secret_manager = {
  staging_federationvisit = {
    id = "staging_federationvisit"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

cloud_run_services = [
  {
    service_name                     = "staging-visit-event-handler"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for region-tenancy-user-staging"
    service_account                  = "staging-visit-event-handler@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    ingress                          = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 10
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
      container_name  = "staging-visit-event-handler"
      container_image = "us-east4-docker.pkg.dev/rbn-development/cloud-run-source-deploy/staging-visit-event-handler:v1.0.0"
      base_image_uri  = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_federationvisit/versions/6"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/staging-visit-event-handler/staging-visit-event-handler.zip"
      function_target          = "handler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]


eventarc_triggers = [
  {
    location = "us-east4"
    name     = "staging-visit-event-handler-staging-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-visit-event-handler@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-visit-event-handler"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "visit-events-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
