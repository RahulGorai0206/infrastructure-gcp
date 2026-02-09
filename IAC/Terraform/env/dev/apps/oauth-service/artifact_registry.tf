module "app_docker_registry" {
  source      = "../../../../modules/app-docker-registry"
  for_each    = var.repo
  project_id  = var.service_project_id
  region_name = each.value.region
  repo_id     = each.value.repo_name
  description = each.value.description
  labels      = each.value.labels
}
