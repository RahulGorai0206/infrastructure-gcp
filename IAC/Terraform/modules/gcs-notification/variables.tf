variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "bucket_name" {
  description = "The name of the Google Cloud Storage bucket."
  type        = string
  default     = "default_bucket"
}

variable "payload_format" {
  description = "The desired content of the payload for the notification. Must be 'JSON_API_V1' or 'NONE'."
  type        = string
  default     = "JSON_API_V1"
}

variable "pubsub_topic_name" {
  description = "The name of the Cloud Pub/Sub topic to which notifications will be published."
  type        = string
}

variable "event_types" {
  description = "List of event types that will trigger notifications."
  type        = list(string)
  default     = ["OBJECT_FINALIZE", "OBJECT_METADATA_UPDATE"]
}

variable "custom_attributes" {
  description = "A set of key/value attribute pairs to attach to each Cloud Pub/Sub message."
  type        = map(string)
  default     = null
}
