service_project_id = "rbn-development"
binding_sa_key     = "auto-desk-booking-scheduled-job-staging"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "auto-desk-booking-scheduled-job-staging-dlq" = {
    topic_name = "automatic-desk-booking-service-dlq-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "automatic-desk-booking-service-dlq-staging-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "auto-desk-booking-scheduled-job-staging" = {
    topic_name = "automatic-desk-booking-service-queue-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "automatic-desk-booking-service-queue-staging"
        dead_letter_topic            = "automatic-desk-booking-service-dlq-staging"
        ack_deadline_seconds         = 10
        filter                       = <<EOF
attributes.data_slug = "default-location" OR attributes."x-goog-cloud-event-source" = "automatic-desk-booking-scheduled-job"
EOF
        enable_exactly_once_delivery = true
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  }
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  auto-desk-booking-scheduled-job-staging = {
    service_account_name = "auto-desk-book-schedule-jb-stg"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "automatic-desk-booking-service-dlq-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "automatic-desk-booking-service-queue-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "automatic-desk-booking-service-dlq-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "automatic-desk-booking-service-queue-staging"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federationreservation",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

# scheduler_jobs = {
#   "auto-desk-book-schedule-jb-stg" = {
#     name                  = "auto-desk-book-schedule-jb-stg-sched-job"
#    # region                = "us-east4"
#    description           = "Scheduler for Cloud Run Jobs"
#     schedule              = "0 * * * *"
#     time_zone             = "America/New_York"
#     service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
#     pubsub_topic          = "cloud-scheduler-to-eventarc-topic"
#     pubsub_topic_data     = "Dummy Data"
#   }
# }

# # ----------------------------------------------------
# # EventArc ---
# # ----------------------------------------------------

# eventarc_triggers = [
#   {
#     location = "us-east4"
#     name     = "auto-desk-booking-scheduled-job-staging-trigger-01"
#     labels = {
#       env    = "dev"
#       region = "us-east4"
#     }
#     service_account_email   = "auto-desk-book-schedule-jb-stg@rbn-development.iam.gserviceaccount.com"
#     destination_run_service = "auto-desk-booking-scheduled-job-staging"
#     destination_run_region  = "us-east4"
#     destination_run_path    = "/"
#     pubsub_topic_name       = "cloud-scheduler-to-eventarc-topic"
#     event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
#   }
# ]
