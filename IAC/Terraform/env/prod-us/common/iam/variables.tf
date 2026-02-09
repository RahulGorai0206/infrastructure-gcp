variable "project_id" {
  description = "The ID of the GCP project to manage IAM policies for."
  type        = string
  default     = "rahul-production-us"
}

variable "service_account_configs" {
  description = "A map of configurations for service accounts, their custom roles, and IAM bindings."
  type = map(object({
    service_account_name = string
    project_level_roles  = list(string)

    # If custom_role_id is null or omitted, no custom role will be created.
    custom_role_id          = optional(string, null)
    custom_role_permissions = optional(list(string), [])
  }))
  default = {}
}

variable "github_sa_iam" {
  description = "Configuration for the GitHub OIDC service account and the roles to be granted."
  type = object({
    service_account_email = string
    iam_roles             = list(string)
  })
  default = null
}

