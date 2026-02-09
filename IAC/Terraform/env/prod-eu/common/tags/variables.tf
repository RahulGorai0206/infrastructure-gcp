# variables.tf (Root Module)

variable "organization_id" {
  type        = string
  description = "The numeric ID of the Google Cloud organization. Set to null if using project_id."
  default     = null
}

variable "project_id" {
  type        = string
  description = "The ID of the Google Cloud project. Set to null if using organization_id."
  default     = null
}

variable "tag_definitions" {
  description = "A map of objects that define tag keys and their corresponding values with optional descriptions."
  type = map(object({
    description = optional(string)
    values = list(object({
      short_name  = string
      description = optional(string)
    }))
  }))
  default = {}
}
