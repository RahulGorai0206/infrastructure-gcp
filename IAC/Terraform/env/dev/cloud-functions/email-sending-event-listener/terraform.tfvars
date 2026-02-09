service_project_id = "rbn-development"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "email-sending-event-listener-staging-queue" = {
    topic_name = "email-sending-event-listener-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "email-sending-event-listener-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "email-sending-event-listener-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "email-sending-event-listener-staging-dlq" = {
    topic_name = "email-sending-event-listener-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "email-sending-event-listener-staging-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  email-sending-event-listener = {
    service_account_name = "email-sending-event-listener"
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
      topic_name = "email-sending-event-listener-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "email-sending-event-listener-staging-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "email-sending-event-listener-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "email-sending-event-listener-staging-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_emailsendingeventlistenerdev",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run_services = [
  {
    service_name                     = "email-sending-event-listener-staging"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20"
    description                      = "Cloud Run Service for email-sending-event-listener-staging"
    service_account                  = "email-sending-event-listener@rbn-development.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/cloud-run-source-deploy/email-sending-event-listener-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "ENVIRONMENT_PROVIDER" = "GCP"
        "PARAM_STORE_PATH"     = "projects/rbn-development/secrets/staging_emailsendingeventlistenerdev/versions/2"
        "GCP_PROJECT_ID"       = "rbn-development"
        "NODE_ENV"             = "staging"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/email-sending-event-listener-staging/email-sending-event-listener-staging.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]
