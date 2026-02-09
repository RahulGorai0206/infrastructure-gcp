moved {
  from = module.artifact_registry["federation-custom-resource-internal-rest"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["federation-custom-resource-internal-rest"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
