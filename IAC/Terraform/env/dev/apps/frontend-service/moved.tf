moved {
  from = module.artifact_registry["frontend-service"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["frontend-service"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
