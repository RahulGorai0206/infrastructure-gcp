service_project_id = "rbn-development"

repo = {
  dev-us-east4-data-pipeline-collator-gar = {
    repo_name   = "dev-us-east4-data-pipeline-collator-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "data-pipeline-collator",
      region      = "us-east4"
    }
  }
}
