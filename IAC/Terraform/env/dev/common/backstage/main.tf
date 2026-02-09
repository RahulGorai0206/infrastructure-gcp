module "artifact_registry" {
  source      = "../../../../modules/artifact-registry"
  region_name = "us-east4"
  project_id  = "rbn-development"
  repo_id     = "backstage"
  format_type = "DOCKER"
  labels = {
    purpose = "backstage",
  }
  immutable_tags = false
  cleanup_policies = {
    "policy_1" = {
      action = "DELETE",
      condition = {
        tag_state  = "UNTAGGED",
        older_than = "7d"
      }
    },
  }
}

