/******************************************
  Project Variables
*******************************************/

variable "service_project_id" {
  type        = string
  description = "The Google Cloud project ID where the resources will be created."
}

variable "region" {
  type        = string
  description = "The Google Cloud region where resources will be created."
}

/******************************************
  Artifact Registry Variables
*******************************************/

/****************************************/
# Secret Manager variables
/****************************************/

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
