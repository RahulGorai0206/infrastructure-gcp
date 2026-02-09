
service_project_id = "rbn-development"

# Artifact Registry
repo = {
  dev-us-east4-revops-cron-jobs-gar = {
    repo_name   = "dev-us-east4-revops-cron-jobs-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "revops-cron-jobs",
      region      = "us-east4"
    }
  }
}

# # ----------------------------------------------------
# # Google Manager certs ---
# # ----------------------------------------------------
# host_project_id   = "rahul-management"
# certificate_name = "dev-revops-cron-jobs-cert"
# domain_names = [
#   "cubev4.rahuldev.co",
# ]
# location                = "global"
