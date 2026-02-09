moved {
  from = module.artifact_registry["ai-agent-insights-ai-assistant"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["ai-agent-insights-ai-assistant"].module.artifact_registry.google_artifact_registry_repository.my_repo
}
