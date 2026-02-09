moved {
  from = module.artifact_registry["map-upload-service"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["map-upload-service"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
