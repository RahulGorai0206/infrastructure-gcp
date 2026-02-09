moved {
  from = module.artifact_registry["insights_pipeline"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["insights_pipeline"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
