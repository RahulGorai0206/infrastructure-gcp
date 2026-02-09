variable "project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "location" {
  description = "The location for the Eventarc trigger."
  type        = string
}

variable "trigger_name" {
  description = "The name of the Eventarc trigger."
  type        = string
}

variable "labels" {
  description = "A map of labels to assign to the trigger."
  type        = map(string)
  default     = {}
}

variable "service_account_email" {
  description = "The email of the service account used by the Eventarc trigger."
  type        = string
}

variable "destination_run_service" {
  description = "The name of the Cloud Run service as the destination."
  type        = string
}

variable "destination_run_region" {
  description = "The region of the Cloud Run service."
  type        = string
}

variable "destination_run_path" {
  description = "The path on the Cloud Run service to receive events."
  type        = string
}

variable "pubsub_topic" {
  description = "The self-link of Pub/Sub topic for Pub/Sub triggers. Leave null for Audit Log triggers."
  type        = string
  default     = null
}

variable "event_filter_type" {
  description = "[Legacy] The type of event to filter (e.g., google.cloud.pubsub.topic.v1.messagePublished)."
  type        = string
  default     = null
}

variable "matching_criteria" {
  description = "A list of event filtering criteria. If provided, this overrides event_filter_type."
  type = list(object({
    attribute = string
    value     = string
    operator  = optional(string)
  }))
  default = []
}
