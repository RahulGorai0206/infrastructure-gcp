variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "gcs_notifications" {
  description = "A map of GCS notification configurations."
  type = map(object({
    bucket_name       = string
    payload_format    = optional(string, "JSON_API_V1")
    pubsub_topic_name = string
    event_types       = optional(list(string), ["OBJECT_FINALIZE", "OBJECT_METADATA_UPDATE"])
    custom_attributes = optional(map(string), {
      new-attribute = "new-attribute-value"
    })
  }))
}