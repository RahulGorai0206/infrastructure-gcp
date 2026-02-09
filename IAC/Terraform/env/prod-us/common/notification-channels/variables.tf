variable "project_id" {
  description = "The GCP project ID where notification channels will be created."
  type        = string
  nullable    = false
}

variable "notification_channels" {
  description = "Map of notification channel configurations."
  type = map(object({
    display_name           = string
    channel_name           = string
    auth_token_secret_name = string
    enabled                = optional(bool, true)
  }))
  nullable = false
}

