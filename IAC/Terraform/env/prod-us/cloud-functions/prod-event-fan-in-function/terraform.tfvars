service_project_id = "rahul-production-us"

# ----------------------------------------------------
# Service Account ---
# ----------------------------------------------------
service_account_configs = {
  prod-event-fan-in = {
    service_account_name = "prod-event-fan-in"
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "production-us-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  },
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_event-fan-in-function",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "production-platform-audit-events"
      role       = "roles/pubsub.publisher"
    },

    "topic-publisher-03" = {
      topic_name = "production-platform-devices-offline-status-detection"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-04" = {
      topic_name = "production-platform-draft-events"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-05" = {
      topic_name = "production-platform-external-account-calendars"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-06" = {
      topic_name = "production-platform-places-campuses_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-07" = {
      topic_name = "production-platform-places-geojson"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-08" = {
      topic_name = "production-platform-places-levels"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-09" = {
      topic_name = "production-platform-places-levels_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-10" = {
      topic_name = "production-platform-places-locations"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-11" = {
      topic_name = "production-platform-places-locations_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-12" = {
      topic_name = "production-platform-places-seats"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-13" = {
      topic_name = "production-platform-places-seats_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-14" = {
      topic_name = "production-platform-places-spaces"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-15" = {
      topic_name = "production-platform-places-spaces_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-16" = {
      topic_name = "production-platform-places-work_areas"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-17" = {
      topic_name = "production-platform-places-zones"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-18" = {
      topic_name = "production-platform-places-zones_policies"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-19" = {
      topic_name = "production-platform-protobuf-api_messages"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-20" = {
      topic_name = "production-platform-scheduling-events"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-21" = {
      topic_name = "production-platform-scheduling-seat_reservations"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-22" = {
      topic_name = "production-platform-settings-users"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-23" = {
      topic_name = "production-platform-users-groups"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-24" = {
      topic_name = "production-platform-auth-activity"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-25" = {
      topic_name = "ticket-calendar-event-listener-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-26" = {
      topic_name = "visit-draft-publisher-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-27" = {
      topic_name = "audit-log-data-pipeline-prod-rahul-api-adapter-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-28" = {
      topic_name = "email-sending-event-listener-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-29" = {
      topic_name = "unhealthy-calendars-production-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-30" = {
      topic_name = "scheduler-production-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-31" = {
      topic_name = "atlas-production-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-32" = {
      topic_name = "deliveries-service-event-handler-production-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-33" = {
      topic_name = "custom-resource-production-platform-event-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-34" = {
      topic_name = "visit-events-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-35" = {
      topic_name = "employee-visit-reservation-handler-production-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-36" = {
      topic_name = "automatic-desk-booking-service-queue-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-37" = {
      topic_name = "work-location-google-cal-subscriber-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-38" = {
      topic_name = "event-audit-log-production-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-39" = {
      topic_name = "webhooks-production-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-40" = {
      topic_name = "hcm-hub-production"
      role       = "roles/pubsub.publisher"
    },
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------
cloud_run_services = [
  {
    service_name                  = "prod-event-fan-in"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for prod-event-fan-in"
    service_account               = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    invoker_iam_disabled          = true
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/prod-event-fan-in-function:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_secret_vars = {
        "TOPIC_MAP" = {
          secret  = "projects/rahul-production-us/secrets/prod_us_event-fan-in-function"
          version = "latest"
        }
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/production-event-fan-in-function/production-event-fan-in-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

# ----------------------------------------------------
# PubSub ---
# ----------------------------------------------------

pubsub_config = {
  "production-platform-audit-events" = {
    topic_name = "production-platform-audit-events"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },

  "production-platform-devices-offline-status-detection" = {
    topic_name = "production-platform-devices-offline-status-detection"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-draft-events" = {
    topic_name = "production-platform-draft-events"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-external-account-calendars" = {
    topic_name = "production-platform-external-account-calendars"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-campuses_policies" = {
    topic_name = "production-platform-places-campuses_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-geojson" = {
    topic_name = "production-platform-places-geojson"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-levels" = {
    topic_name = "production-platform-places-levels"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-levels_policies" = {
    topic_name = "production-platform-places-levels_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-locations" = {
    topic_name = "production-platform-places-locations"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-locations_policies" = {
    topic_name = "production-platform-places-locations_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-seats" = {
    topic_name = "production-platform-places-seats"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-seats_policies" = {
    topic_name = "production-platform-places-seats_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-spaces" = {
    topic_name = "production-platform-places-spaces"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-spaces_policies" = {
    topic_name = "production-platform-places-spaces_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-work_areas" = {
    topic_name = "production-platform-places-work_areas"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-zones" = {
    topic_name = "production-platform-places-zones"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-places-zones_policies" = {
    topic_name = "production-platform-places-zones_policies"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-protobuf-api_messages" = {
    topic_name = "production-platform-protobuf-api_messages"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-scheduling-events" = {
    topic_name = "production-platform-scheduling-events"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-scheduling-seat_reservations" = {
    topic_name = "production-platform-scheduling-seat_reservations"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-settings-users" = {
    topic_name = "production-platform-settings-users"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-users-groups" = {
    topic_name = "production-platform-users-groups"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-auth-activity" = {
    topic_name = "production-platform-auth-activity"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "event-audit-log-production-topic" = {
    topic_name = "event-audit-log-production-topic"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "user-presence-production" = {
    topic_name   = "user-presence-production"
    create_topic = false
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
}


# ----------------------------------------------------
# Eventarc ---
# ----------------------------------------------------
eventarc_triggers = [
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-01"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-audit-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-02"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-auth-activity"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-03"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-devices-offline-status-detection"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-04"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-draft-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-05"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-external-account-calendars"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-06"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-campuses_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-07"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-geojson"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-08"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-levels"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-09"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-levels_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-10"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-locations"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-11"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-locations_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-12"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-seats"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-13"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-seats_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-14"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-spaces"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-15"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-spaces_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-16"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-work_areas"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-17"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-zones"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-18"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-places-zones_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-19"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-protobuf-api_messages"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-20"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-scheduling-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-21"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-scheduling-seat_reservations"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-22"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-settings-users"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-23"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "production-platform-users-groups"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "prod-event-fan-in-prod-trigger-25"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    service_account_email   = "prod-event-fan-in@rahul-production-us.iam.gserviceaccount.com"
    destination_run_service = "prod-event-fan-in"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "user-presence-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
