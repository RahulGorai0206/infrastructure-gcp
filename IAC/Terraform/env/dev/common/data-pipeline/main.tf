module "serverless_pipeline" {
  source = "../../../../modules/serverless-data-pipeline"

  project_id = "rbn-development"
  dataset_id = "pipeline_data_lake"

  pipeline_config = {
    "staging-platform-audit-events" = {
      table_retention_days = 90
      routing_subscriptions = {
        "event-audit-log-staging-topic" = {}
      }
    },
    "staging-platform-auth-activity" = {
      routing_subscriptions = {
        "audit-log-data-pipeline-staging-rahul-api-adapter-queue" = {}
      }
    },
    "staging-platform-devices-offline-status-detection" = {
      table_retention_days = 90
      routing_subscriptions = {
        "email-sending-event-listener-staging-queue" = {}
      }
    },
    "staging-platform-draft-events" = {
      routing_subscriptions = {
        "draft-staging" = {}
      }
    },
    "staging-platform-external-account-calendars" = {
      routing_subscriptions = {
        "unhealthy-calendars-staging-queue" = {}
      }
    },
    "staging-platform-places-campuses_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-geojson" = {
      table_retention_days = 90
      routing_subscriptions = {
        "atlas-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-levels" = {
      table_retention_days = 90
      routing_subscriptions = {
        "deliveries-service-event-handler-staging-queue" = {}
      }
    },
    "staging-platform-places-levels_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-locations" = {
      table_retention_days = 90
      routing_subscriptions = {
        "deliveries-service-event-handler-staging-queue" = {},
        "scheduler-staging-data-pipeline-queue"          = {},
        "custom-resource-staging-platform-data-queue"    = {},
        "visit-events-staging"                           = {}
      }
    },
    "staging-platform-places-locations_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue"       = {},
        "custom-resource-staging-platform-data-queue" = {}
      }
    },
    "staging-platform-places-seats" = {
      table_retention_days = 90
      routing_subscriptions = {
        "atlas-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-seats_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-spaces" = {
      table_retention_days = 90
      routing_subscriptions = {
        "deliveries-service-event-handler-staging-queue" = {},
        "atlas-staging-data-pipeline-queue"              = {}
      }
    },
    "staging-platform-places-spaces_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-work_areas" = {
      table_retention_days = 90
      routing_subscriptions = {
        "atlas-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-zones" = {
      table_retention_days = 90
      routing_subscriptions = {
        "atlas-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-places-zones_policies" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-protobuf-api_messages" = {
      table_retention_days = 7
      routing_subscriptions = {
        "webhooks-staging-data-pipeline-queue" = {}
      }
    },
    "staging-platform-scheduling-events" = {
      table_retention_days = 90
      routing_subscriptions = {
        "visit-draft-publisher-staging"          = {},
        "ticket-calendar-event-listener-staging" = {}
      }
    },
    "staging-platform-scheduling-seat_reservations" = {
      table_retention_days = 90
      routing_subscriptions = {
        "scheduler-staging-data-pipeline-queue"            = {},
        "employee-visit-reservation-handler-staging-queue" = {}
      }
    },
    "staging-platform-settings-users" = {
      table_retention_days = 90
      routing_subscriptions = {
        "automatic-desk-booking-service-queue-staging"      = {},
        "work-location-google-cal-subscriber-queue-staging" = {}
      }
    },
    "staging-platform-users-groups" = {
      table_retention_days = 90
      routing_subscriptions = {
        "hcm-hub-staging" = {}
      }
    },
    "user-presence-staging" = {
      routing_subscriptions = {
        "employee-visit-reservation-handler-staging-queue" = {}
      }
    }
  }
}