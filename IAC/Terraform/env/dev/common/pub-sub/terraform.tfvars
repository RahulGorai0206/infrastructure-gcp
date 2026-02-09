service_project_id = "rbn-development"

pubsub_config = {

  "event-audit-log-staging-topic" = {
    service_project_id = "rbn-development"
    topic_name         = "event-audit-log-staging-topic"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "unhealthy-calendars-staging-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "unhealthy-calendars-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "unhealthy-calendars-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "unhealthy-calendars-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "unhealthy-calendars-staging-dlq" = {
    topic_name = "unhealthy-calendars-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "unhealthy-calendars-staging-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
  "atlas-staging-data-pipeline-topic" = {
    service_project_id = "rbn-development"
    topic_name         = "atlas-staging-data-pipeline-topic"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "deliveries-service-event-handler-staging-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "deliveries-service-event-handler-staging-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    # pull_subscriptions = [
    #   {
    #     name                         = "deliveries-service-event-handler-staging-subscription"
    #     ack_deadline_seconds         = 10
    #     enable_exactly_once_delivery = true
    #     dead_letter_topic            = "deliveries-service-event-handler-staging-dlq"
    #     maximum_backoff              = "600s"
    #     minimum_backoff              = "10s"
    #   },
    # ]
  },
  "deliveries-service-event-handler-staging-dlq" = {
    topic_name = "deliveries-service-event-handler-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "deliveries-service-event-handler-staging-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "custom-resource-staging-platform-data-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "custom-resource-staging-platform-data-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "custom-resource-staging-platform-data-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-staging-platform-data-queue-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "custom-resource-staging-platform-data-queue-dlq" = {
    topic_name = "custom-resource-staging-platform-data-queue-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-staging-platform-data-queue-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
  "atlas-staging-data-pipeline-queue" = {
    service_project_id = "rbn-development"
    topic_name         = "atlas-staging-data-pipeline-queue"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "event-audit-log-staging-dlq" = {
    service_project_id = "rbn-development"
    topic_name         = "event-audit-log-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "event-audit-log-staging-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "staging-event-pipeline-topic-dlq" = {
    service_project_id = "rbn-development"
    topic_name         = "staging-event-pipeline-topic-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "staging-event-pipeline-topic-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
}

