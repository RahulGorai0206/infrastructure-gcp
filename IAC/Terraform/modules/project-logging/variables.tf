variable "project_id" {
  description = "The project ID."
  type        = string
}

variable "audit_bucket_name" {
  description = "The name of the GCS bucket to store audit logs."
  type        = string
}

variable "audit_bucket_location" {
  description = "The location of the GCS bucket."
  type        = string
  default     = "US"
}

variable "audit_retention_days" {
  description = "Number of days to keep audit logs in GCS."
  type        = number
  default     = 365
}

variable "ingestion_config" {
  description = "Map of service names to sample rate (0.0 to 1.0) for Cloud Logging ingestion. 0.0 means no ingestion (audit only). 1.0 means full ingestion."
  type        = map(number)
  default     = {}
}

variable "force_destroy_bucket" {
  description = "Whether to force destroy the bucket even if it contains objects."
  type        = bool
  default     = false
}