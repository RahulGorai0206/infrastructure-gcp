variable "service_project_id" {
  description = "The ID of the GCP project where the Cloud Run services will be created."
  type        = string
}

variable "binding_sa_key" {
  description = "The sa key for the binding which holds the cloud service name."
  type        = string
}

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------
variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
  }))
  default = {}
}


# variable "bucket_iam_bindings" {
#   description = "A map where the key is a unique identifier (e.g., bucket name) and the value is an object defining the bucket and the role for IAM binding."
#   type = map(object({
#     bucket = string
#     role   = string
#   }))
# }

variable "secret_iam_bindings" {
  description = "A map of IAM member bindings for the secrets."
  type = map(object({
    secret_name = string
    role        = string
  }))
  default = {}
}


variable "pubsub_iam_bindings" {
  description = "A configuration for Pub/Sub IAM bindings, containing separate maps for topic and subscription bindings."
  type = object({
    topic_bindings = optional(map(object({
      topic_name = string
      role       = string
    })), {})
    subscription_bindings = optional(map(object({
      subscription_name = string
      role              = string
    })), {})
  })

  default = {
    topic_bindings        = {}
    subscription_bindings = {}
  }
}
# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

variable "pubsub_config" {
  description = "The details of the Pub/Sub"
  type = map(object({
    topic_name          = string,
    topic_labels        = optional(map(string)),
    subscription_labels = optional(map(string)),
    pull_subscriptions = optional(list(object({
      name                         = string,
      ack_deadline_seconds         = optional(number),
      expiration_policy            = optional(string),
      dead_letter_topic            = optional(string),
      max_delivery_attempts        = optional(number),
      retain_acked_messages        = optional(bool),
      message_retention_duration   = optional(string),
      maximum_backoff              = optional(string),
      minimum_backoff              = optional(string),
      filter                       = optional(string),
      enable_message_ordering      = optional(bool),
      service_account              = optional(string),
      enable_exactly_once_delivery = optional(bool),
    })), [])
    push_subscriptions = optional(list(object({
      name                       = string,
      ack_deadline_seconds       = optional(number),
      push_endpoint              = optional(string),
      x-goog-version             = optional(string),
      oidc_service_account_email = optional(string),
      audience                   = optional(string),
      expiration_policy          = optional(string),
      dead_letter_topic          = optional(string),
      retain_acked_messages      = optional(bool),
      message_retention_duration = optional(string),
      max_delivery_attempts      = optional(number),
      maximum_backoff            = optional(string),
      minimum_backoff            = optional(string),
      filter                     = optional(string),
      enable_message_ordering    = optional(bool),
      no_wrapper                 = optional(bool),
      write_metadata             = optional(bool),
    })), [])
    cloud_storage_subscriptions = optional(list(object({
      name                       = string,
      bucket                     = string,
      filename_prefix            = optional(string),
      filename_suffix            = optional(string),
      filename_datetime_format   = optional(string),
      max_duration               = optional(string),
      max_bytes                  = optional(string),
      max_messages               = optional(string),
      output_format              = optional(string),
      write_metadata             = optional(bool),
      use_topic_schema           = optional(bool),
      ack_deadline_seconds       = optional(number),
      retain_acked_messages      = optional(bool),
      message_retention_duration = optional(string),
      enable_message_ordering    = optional(bool),
      expiration_policy          = optional(string),
      filter                     = optional(string),
      dead_letter_topic          = optional(string),
      max_delivery_attempts      = optional(number),
      maximum_backoff            = optional(string),
      minimum_backoff            = optional(string)
    })), [])
    schema = optional(object({
      name       = string
      type       = string
      definition = string
      encoding   = string
    }), null)
    topic_message_retention_duration = optional(string, null)
  }))
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

# variable "scheduler_jobs" {
#   description = "A map of Cloud Scheduler jobs to create. The key is a logical name for the job."
#   type = map(object({
#     name                  = string
#     region                = string
#     target_service_name   = optional(string)
#     schedule              = string
#     http_method           = optional(string)
#     http_body             = optional(string, "{}")
#     description           = optional(string)
#     time_zone             = optional(string)
#     attempt_deadline      = optional(string)
#     retry_count           = optional(number)
#     auth_method           = optional(string, null)
#     service_account_email = optional(string)
#     oidc_audience         = optional(string)
#     oauth_scope           = optional(string)
#     pubsub_topic_data     = optional(string)
#     pubsub_topic          = optional(string)
#   }))
#   default = {}
# }
# # ----------------------------------------------------
# # EventArc ---
# # ----------------------------------------------------

# variable "eventarc_triggers" {
#   description = "A list of Eventarc triggers with all configurations."
#   type = list(object({
#     location                = string
#     name                    = string
#     labels                  = map(string)
#     service_account_email   = string
#     destination_run_service = string
#     destination_run_region  = string
#     destination_run_path    = string
#     pubsub_topic_name       = string
#     event_filter_type       = string
#   }))
#   default = [{
#     location = "us-east4"
#     name     = "my-first-trigger"
#     labels = {
#       "app" = "cloud-run"
#     }
#     service_account_email   = "my-service-account@my-gcp-project-id.iam.gserviceaccount.com"
#     destination_run_service = "my-cloud-run-service"
#     destination_run_region  = "us-east4"
#     destination_run_path    = "/"
#     pubsub_topic_name       = "my-topic-one"
#     event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
#   }]
# }
