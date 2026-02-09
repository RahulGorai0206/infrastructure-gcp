variable "name" {
  description = "The display name of the project"
  type        = string
}

variable "project_id" {
  description = "The project ID"
  type        = string
}

variable "billing_account_id" {
  description = "The billing account ID"
  type        = string
}

variable "folder_id" {
  description = "The folder ID where the project will be created"
  type        = string
  default     = ""
}

variable "org_id" {
  description = "The organization ID for organization-level projects"
  type        = string
  default     = ""
}

variable "labels" {
  description = "The labels to apply to the project"
  type        = map(string)
  default     = {}
}

variable "iam_members_bindings" {
  description = "Map of IAM roles to lists of members"
  type        = map(list(string))
  default     = {}
}

variable "tag_key_id" {
  description = "The tag key ID for this project"
  type        = string
  default     = ""
}

variable "tag_value_id" {
  description = "The tag value ID for this project"
  type        = string
  default     = ""
}

variable "env_tag" {
  description = "The short name for the tag value"
  type        = string
  default     = ""

  validation {
    condition     = var.env_tag == "" || (length(var.env_tag) >= 1 && length(var.env_tag) <= 63)
    error_message = "env_tag must be empty or between 1-63 characters."
  }
}

variable "enable_tagging" {
  description = "Whether to enable tagging for project"
  type        = bool
  default     = true
}

variable "tag_description" {
  description = "The description for the tag value"
  type        = string
  default     = ""
}

variable "custom_roles" {
  description = "List of custom IAM roles to create for this project"
  type = list(object({
    role_id     = string
    title       = string
    description = string
    permissions = list(string)
  }))
  default = []
}

variable "custom_role_bindings" {
  description = "Map of custom roles to lists of members to bind to the project"
  type        = map(list(string))
  default     = {}
}
