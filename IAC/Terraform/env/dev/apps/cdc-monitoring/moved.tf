# ABOUTME: Moved blocks for resource renames
# ABOUTME: Handles migration from old resource names to new naming conventions

moved {
  from = module.secret-manager["cdc-monitoring"]
  to   = module.secret_manager["cdc-monitoring"]
}

