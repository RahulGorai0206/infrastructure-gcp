/******************************************
Project related Details
 *****************************************/

service_project_id = "rahul-production-eu"

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "email-sending-event-listener-production" = {
    topic_name = "email-sending-event-listener-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "email-sending-event-listener-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "email-sending-event-listener-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "email-sending-event-listener-production-dlq" = {
    topic_name = "email-sending-event-listener-production-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "email-sending-event-listener-production-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

/******************************************
  Details of Service Accounts
 *****************************************/


service_account_configs = {
  email-sending-event-listener = {
    service_account_name = "email-sending-event-listener"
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
      topic_name = "email-sending-event-listener-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "email-sending-event-listener-production-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "email-sending-event-listener-production-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "email-sending-event-listener-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_emailsendingeventlistenerprod",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Function
 *****************************************/

cloud_run_services = [
  {
    service_name                  = "email-sending-event-listener-prod"
    location                      = "europe-west3"
    node_version                  = "20"
    description                   = "Cloud Run Service for email-sending-event-listener-prod"
    service_account               = "email-sending-event-listener@rahul-production-eu.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 1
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/cloud-run-source-deploy/email-sending-event-listener-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-eu/secrets/prod_eu_emailsendingeventlistenerprod/versions/3"
        "NODE_ENV"         = "production"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-eu-cloud-function-source-eu-west3-gcs/prod-zips/email-sending-event-listener-production/email-sending-event-listener-production.zip"
      function_target          = "gcpHandler"
      base_image               = "europe-west3-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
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
    name     = "email-sending-event-listener-prod-trigger-01"
    labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    service_account_email   = "email-sending-event-listener@rahul-production-eu.iam.gserviceaccount.com"
    destination_run_service = "email-sending-event-listener-prod"
    destination_run_region  = "europe-west3"
    destination_run_path    = "/"
    pubsub_topic_name       = "email-sending-event-listener-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
