### Google Managed certificate

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}


### Artifact Registry

variable "repo" {
  description = "The details of the Artifact Registries"
  type = map(object({
    repo_name   = string,
    region      = string,
    description = string,
    labels      = map(string)
  }))
}
