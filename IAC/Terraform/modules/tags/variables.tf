variable "organization_id" {
  type        = string
  description = "The numeric ID of the Google Cloud organization. Must be null if project_id is set."
  default     = null
}

variable "project_id" {
  type        = string
  description = "The ID of the Google Cloud project. Must be null if organization_id is set."
  default     = null
}

variable "tags" {
  description = "A map of objects defining tag keys and their values."
  type = map(object({
    description = optional(string)
    values = list(object({
      short_name  = string
      description = optional(string)
    }))
  }))
  default = {}
}
