moved {
  from = module.artifact_registry["federation-communication"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["federation-communication"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
