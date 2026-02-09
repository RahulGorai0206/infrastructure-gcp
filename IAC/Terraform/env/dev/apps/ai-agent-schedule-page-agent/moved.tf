moved {
  from = module.artifact_registry["ai-agent-schedule-page-agent"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["ai-agent-scheduling-agent"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
