/**
 * The migration job inherits the same secrets and permissions as the federation-audit
 * Image and arguments can be overridden at runtime via Cloud Console
 */

module "federation_audit_migration" {
  source       = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"
  project_id   = var.service_project_id
  location     = "europe-west3"
  service_name = "federation-audit"
  environment  = "prod-eu"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-audit-gar/federation-audit:production-migration"

  container_command = []
  argument          = []

  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  volumes       = var.cloud_run["federation-audit"].volumes
  volume_mounts = var.cloud_run["federation-audit"].containers[0].volume_mounts

  limits = {
    cpu    = "1000m"
    memory = "512Mi"
  }

  timeout     = "1800s"
  task_count  = 1
  parallelism = 1

  vpc_access            = var.cloud_run["federation-audit"].vpc_access
  service_account_email = var.cloud_run["federation-audit"].service_account

  invoker_members = [
    "serviceAccount:${var.cloud_run["federation-audit"].service_account}"
  ]

  labels = {
    env         = "prod-eu"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "federation-audit"
  }
}
