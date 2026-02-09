variable "project_id" {
  description = "The Google Cloud project ID"
  type        = string
}

variable "instance_name" {
  description = "The Cloud SQL instance name"
  type        = string
}

variable "iam_group_emails" {
  description = "List of IAM group emails to grant database access"
  type        = list(string)
  default     = []
}

variable "instance_dependency" {
  description = "Dependency on the Cloud SQL instance (for proper resource ordering)"
  type        = any
  default     = null
}
