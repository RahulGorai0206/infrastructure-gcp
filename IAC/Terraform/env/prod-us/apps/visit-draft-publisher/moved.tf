moved {
  from = module.artifact_registry["webhooks-service"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["webhooks-service"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
