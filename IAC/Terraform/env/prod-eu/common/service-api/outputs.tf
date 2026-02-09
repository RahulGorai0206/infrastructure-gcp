output "all_activated_apis" {
  description = "A single, distinct list of all activated APIs across all managed projects."
  value = distinct(flatten([
    for module_instance in module.project_services_api : module_instance.enabled_apis
  ]))
}
