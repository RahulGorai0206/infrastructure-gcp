moved {
  from = module.artifact_registry["repo_01"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["repo_01"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
