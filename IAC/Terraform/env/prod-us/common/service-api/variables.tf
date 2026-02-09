variable "project_services_api" {
  description = "A map of projects and the APIs to enable within them."
  type = map(
    object(
      {
        project_id                  = string
        activate_apis               = list(string)
        disable_dependent_services  = optional(bool)
        disable_services_on_destroy = optional(bool)
      }
    )
  )
  default = {}
}
