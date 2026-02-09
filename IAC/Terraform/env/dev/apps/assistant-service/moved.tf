moved {
  from = module.artifact_registry["assistant-service"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["assistant-service"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
