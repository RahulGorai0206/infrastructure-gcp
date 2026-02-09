service_project_id = "rahul-production-us"
binding_sa_key     = "auto-desk-booking-scheduled-job-prod"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "automatic-desk-booking-service-queue-production-dlq" = {
    topic_name = "automatic-desk-booking-service-queue-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "automatic-desk-booking-service-queue-production-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "automatic-desk-booking-service-queue-production" = {
    topic_name = "automatic-desk-booking-service-queue-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "automatic-desk-booking-service-queue-production"
        dead_letter_topic            = "automatic-desk-booking-service-queue-production-dlq"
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
  auto-desk-booking-scheduled-job-prod = {
    service_account_name = "auto-desk-book-schedule-jb-prd"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "automatic-desk-booking-service-queue-production-dlq"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "automatic-desk-booking-service-queue-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "automatic-desk-booking-service-queue-production-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "automatic-desk-booking-service-queue-production"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federationreservation",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

# scheduler_jobs = {
#   "auto-desk-book-schedule-jb-prd" = {
#     name                  = "auto-desk-book-schedule-jb-prd-sched-job"
#    # region                = "us-east4"
#    description           = "Scheduler for Cloud Run Jobs"
#     schedule              = "30 4 30 2 *" # TODO: enable, original schedule: "0 * * * *"
#     time_zone             = "America/New_York"
#     service_account_email = "prod-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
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
#     name     = "auto-desk-booking-scheduled-job-prod-trigger-01"
#     labels = {
#       env    = "prod-us"
#       region = "us-east4"
#     }
#     service_account_email   = "auto-desk-book-schedule-jb-prd@rahul-production-us.iam.gserviceaccount.com"
#     destination_run_service = "auto-desk-booking-scheduled-job-prod"
#     destination_run_region  = "us-east4"
#     destination_run_path    = "/"
#     pubsub_topic_name       = "cloud-scheduler-to-eventarc-topic"
#     event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
#   }
# ]
