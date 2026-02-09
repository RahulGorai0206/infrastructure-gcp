variable "project_id" {
  description = "The GCP project ID where CloudSQL instances are located"
  type        = string
}

variable "ro_groups" {
  description = "List of read-only group emails that should have access only to replica instances"
  type        = list(string)
  default     = []
}

variable "rw_groups" {
  description = "List of read-write group emails that should have access to all instances"
  type        = list(string)
  default     = []
}

variable "db_writer_instance_names" {
  description = "List of Cloud SQL writer instance names to block from read-only groups. Required for read-only group restrictions to work."
  type        = list(string)
  default     = []
}

