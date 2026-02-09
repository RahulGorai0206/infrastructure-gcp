service_project_id = "rbn-development"

service_account_configs = {
  staging-event-fan-in-function = {
    service_account_name = "staging-event-fan-in-function"
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  },
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_event-fan-in-function",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "event-audit-log-staging-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "audit-log-data-pipeline-staging-rahul-api-adapter-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "email-sending-event-listener-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-04" = {
      topic_name = "draft-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-05" = {
      topic_name = "unhealthy-calendars-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-06" = {
      topic_name = "scheduler-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-07" = {
      topic_name = "atlas-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-08" = {
      topic_name = "deliveries-service-event-handler-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-09" = {
      topic_name = "deliveries-service-event-handler-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-10" = {
      topic_name = "custom-resource-staging-platform-data-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-11" = {
      topic_name = "visit-events-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-12" = {
      topic_name = "custom-resource-staging-platform-data-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-13" = {
      topic_name = "atlas-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-14" = {
      topic_name = "deliveries-service-event-handler-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-15" = {
      topic_name = "atlas-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-16" = {
      topic_name = "atlas-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-17" = {
      topic_name = "atlas-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-18" = {
      topic_name = "webhooks-staging-data-pipeline-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-19" = {
      topic_name = "visit-draft-publisher-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-20" = {
      topic_name = "ticket-calendar-event-listener-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-21" = {
      topic_name = "employee-visit-reservation-handler-staging-queue"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-22" = {
      topic_name = "automatic-desk-booking-service-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-23" = {
      topic_name = "work-location-google-cal-subscriber-queue-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-24" = {
      topic_name = "hcm-hub-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

cloud_run_services = [
  {
    service_name                     = "staging-event-fan-in-function"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for staging-event-fan-in-function"
    service_account                  = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/staging-event-fan-in-function:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_secret_vars = {
        "TOPIC_MAP" = {
          secret  = "staging_event-fan-in-function"
          version = "6"
        }
      }
      # env_vars = {
      #   "" = "staging_event-fan-in-function"
      # }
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/staging-event-fan-in-function/staging-event-fan-in-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

eventarc_triggers = [
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-01"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-audit-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-02"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-auth-activity"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-03"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-devices-offline-status-detection"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-04"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-draft-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-05"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-external-account-calendars"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-06"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-campuses_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-07"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-geojson"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-08"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-levels"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-09"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-levels_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-10"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-locations"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-11"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-locations_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-12"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-seats"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-13"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-seats_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-14"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-spaces"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-15"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-spaces_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-16"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-work_areas"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-17"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-zones"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-18"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-places-zones_policies"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-19"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-protobuf-api_messages"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-20"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-scheduling-events"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-21"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-scheduling-seat_reservations"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-22"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-settings-users"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-23"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "staging-platform-users-groups"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  },
  {
    location = "us-east4"
    name     = "staging-event-fan-in-function-staging-trigger-24"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
    service_account_email   = "staging-event-fan-in-function@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "staging-event-fan-in-function"
    destination_run_region  = "us-east4"
    destination_run_path    = "/"
    pubsub_topic_name       = "user-presence-staging"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
