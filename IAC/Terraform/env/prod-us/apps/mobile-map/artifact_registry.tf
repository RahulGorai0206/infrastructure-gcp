module "app_docker_registry" {
  source = "../../../../modules/app-docker-registry"

  for_each = toset(["dev-us-east4-collabscore-gar"])

  project_id  = var.service_project_id
  region_name = var.region
  repo_id     = each.key
}
