variable "project_id" {
  description = "The GCP project ID for the prod-us environment."
  type        = string
}

variable "region" {
  description = "The GCP region for the prod-us environment."
  type        = string
}

variable "ingestion_config" {
  description = "Map of service names to sample rate (0.0 to 1.0) for Cloud Logging ingestion."
  type        = map(number)
  default     = {}
}

variable "audit_bucket_name" {
  description = "Name of the GCS bucket for audit logs."
  type        = string
  default     = "rahul-production-us-request-logs-archive"
}