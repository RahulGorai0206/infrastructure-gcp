resource "google_bigquery_dataset" "main" {
  dataset_id = var.dataset_id
  project    = var.project_id
  location   = "US"
}

# 1. BigQuery Tables (One per topic)
#    Creates a time-partitioned table for raw events.
resource "google_bigquery_table" "raw_events" {
  for_each = var.pipeline_config

  project    = var.project_id
  dataset_id = google_bigquery_dataset.main.dataset_id
  # BigQuery tables cannot contain dashes, replace with underscores
  table_id = replace(each.key, "-", "_")

  time_partitioning {
    type          = each.value.partition_type
    field         = "publish_time" # Partition by the event's publish timestamp
    expiration_ms = each.value.table_retention_days != null ? each.value.table_retention_days * 86400000 : null
  }

  # Universal Schema for raw events
  # We use the JSON type for payload flexibility
  schema = <<EOF
[
  { "name": "data", "type": "JSON", "mode": "NULLABLE" },
  { "name": "publish_time", "type": "TIMESTAMP", "mode": "REQUIRED" },
  { "name": "attributes", "type": "JSON", "mode": "NULLABLE" },
  { "name": "message_id", "type": "STRING", "mode": "NULLABLE" },
  { "name": "subscription_name", "type": "STRING", "mode": "NULLABLE" },
  { "name": "ordering_key", "type": "STRING", "mode": "NULLABLE" }
]
EOF

  labels = merge(each.value.labels, { "managed-by" = "terraform-serverless-pipeline" })
}

# 2. Pub/Sub Topics & Subscriptions
#    Uses the existing 'pub-sub' module to manage the topic and subscriptions.
module "topic" {
  source   = "../pub-sub"
  for_each = var.pipeline_config

  depends_on = [module.dlq_topic]

  project_id = var.project_id
  topic      = each.key

  topic_message_retention_duration = each.value.message_retention_duration
  topic_labels                     = each.value.labels

  # 3. The BigQuery Subscription (The "Pipe")
  #    Directly writes messages to the created BigQuery Table.
  bigquery_subscriptions = [
    {
      name           = "bq-${each.key}"
      table          = "${var.project_id}:${var.dataset_id}.${google_bigquery_table.raw_events[each.key].table_id}"
      write_metadata = true # Magic flag: captures publish_time, attributes, etc.

      # Dead Letter Queue for reliability
      dead_letter_topic     = "projects/${var.project_id}/topics/${each.key}-dlq"
      max_delivery_attempts = 5
    }
  ]

  # Routing / Fan-Out Subscriptions (Topology-based)
  pull_subscriptions = [
    for name, config in each.value.routing_subscriptions : {
      name                    = "${name}--${each.key}"
      filter                  = config.filter
      enable_message_ordering = each.value.enable_message_ordering
    }
    if config.push_endpoint == null
  ]

  push_subscriptions = [
    for name, config in each.value.routing_subscriptions : {
      name                    = "${name}--${each.key}"
      filter                  = config.filter
      enable_message_ordering = each.value.enable_message_ordering
      push_endpoint           = config.push_endpoint
    }
    if config.push_endpoint != null
  ]
}

# 4. DLQ Topic (Safety Net)
#    Ensures failed insertions are saved for manual inspection.
module "dlq_topic" {
  source   = "../pub-sub"
  for_each = var.pipeline_config

  project_id = var.project_id
  topic      = "${each.key}-dlq"
}