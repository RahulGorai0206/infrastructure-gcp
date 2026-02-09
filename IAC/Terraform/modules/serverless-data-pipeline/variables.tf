variable "project_id" {
  type        = string
  description = "The GCP Project ID"
}

variable "dataset_id" {
  type        = string
  description = "The BigQuery Dataset ID where tables will be created"
}

variable "pipeline_config" {
  description = "Map of topic names to their configuration"
  type = map(object({
    # BigQuery Config
    table_retention_days = optional(number, 366)
    partition_type       = optional(string, "DAY")

    # Pub/Sub Config
    message_retention_duration = optional(string, "604800s") # 7 days
    labels                     = optional(map(string), {})

    # Ordering
    enable_message_ordering = optional(bool, false)

    # Routing (Topology-based)
    # Map of "Subscriber Name" -> Config
    routing_subscriptions = optional(map(object({
      filter        = optional(string)
      push_endpoint = optional(string)
    })), {})
  }))
}