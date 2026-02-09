moved {
  from = module.artifact_registry["dev-us-east4-feature-flag-service-gar"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["dev-us-east4-feature-flag-service-gar"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
