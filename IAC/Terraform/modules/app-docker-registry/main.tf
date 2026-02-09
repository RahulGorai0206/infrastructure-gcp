locals {
  default_cleanup_policies = {
    "delete-untagged" = {
      action = "DELETE",
      condition = {
        tag_state  = "UNTAGGED",
        older_than = "7d"
      }
    },
    "delete-old-branches" = {
      action = "DELETE",
      condition = {
        tag_state    = "TAGGED",
        tag_prefixes = ["main", "master"],
        older_than   = "30d"
      }
    },
    "keep-releases" = {
      action = "KEEP",
      condition = {
        tag_state    = "TAGGED",
        tag_prefixes = ["dev", "staging", "production", "v"]
      }
    }
  }
}

module "artifact_registry" {
  source = "../artifact-registry"

  project_id       = var.project_id
  region_name      = var.region_name
  repo_id          = var.repo_id
  format_type      = "DOCKER"
  description      = var.description
  labels           = var.labels
  immutable_tags   = false
  cleanup_policies = local.default_cleanup_policies
}