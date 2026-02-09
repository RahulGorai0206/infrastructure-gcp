moved {
  from = module.artifact_registry["federation-custom-resource-policy-enforcer"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["federation-custom-resource-policy-enforcer"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
