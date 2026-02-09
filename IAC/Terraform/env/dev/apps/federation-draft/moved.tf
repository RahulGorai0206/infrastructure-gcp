moved {
  from = module.artifact_registry["federation-draft"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["federation-draft"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
