/******************************************
  Project Variables
*******************************************/

variable "service_project_id" {
  type = string
}

variable "region" {
  type        = string
  description = "The Google Cloud region where resources will be created."
}

/******************************************
  Artifact Registry Variables
*******************************************/

variable "repo" {
  description = "A map of configurations for artifact registries."
  type = map(object({
    repo_name      = string
    region         = string
    format         = string
    description    = string
    labels         = map(string)
    immutable_tags = bool
    cleanup_policies = map(object({
      action = string
      condition = object({
        tag_state    = optional(string)
        tag_prefixes = optional(list(string))
        older_than   = optional(string)
      })
    }))
  }))
  default = {}
}

/****************************************/
# Secret Manager variables
/****************************************/

variable "secret_manager" {
  description = "The details of the Secret Manager."
  type = map(object({
    id     = string,
    labels = map(string)
  }))
  default = {}
}

/******************************************
  Service Account Variables
 *****************************************/

variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name    = string
    project_level_roles     = list(string)
    custom_role_id          = optional(string)
    custom_role_permissions = optional(list(string), [])
  }))
  default = {}
}
