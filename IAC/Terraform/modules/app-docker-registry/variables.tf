variable "project_id" {
  description = "The ID of the Google Cloud project."
  type        = string
}

variable "region_name" {
  description = "The region where the Artifact Registry repository will be created."
  type        = string
}

variable "repo_id" {
  description = "The ID of the Artifact Registry repository."
  type        = string
}

variable "description" {
  description = "A description for the Artifact Registry repository."
  type        = string
  default     = "Docker repository for application images."
}

variable "labels" {
  description = "A map of labels to assign to the repository."
  type        = map(string)
  default     = {}
}