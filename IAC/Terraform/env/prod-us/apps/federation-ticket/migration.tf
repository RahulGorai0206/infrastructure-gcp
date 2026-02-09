/**
 * The migration job inherits the same secrets and permissions as the federation-ticket
 * Image and arguments can be overridden at runtime via Cloud Console
 */

module "federation_ticket_migration" {
  source       = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"
  project_id   = var.service_project_id
  location     = var.region
  service_name = "federation-ticket"
  environment  = "prod-us"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-ticket-gar/rahul-graphql-ticket:production-migration"

  container_command = []
  argument          = []

  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  volumes       = var.cloud_run["federation-ticket"].volumes
  volume_mounts = var.cloud_run["federation-ticket"].containers[0].volume_mounts

  limits = {
    cpu    = "1000m"
    memory = "512Mi"
  }

  timeout     = "1800s"
  task_count  = 1
  parallelism = 1

  vpc_access            = var.cloud_run["federation-ticket"].vpc_access
  service_account_email = var.cloud_run["federation-ticket"].service_account

  invoker_members = [
    "serviceAccount:${var.cloud_run["federation-ticket"].service_account}"
  ]

  labels = {
    env         = "prod-us"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "federation-ticket"
  }

  depends_on = [
    module.service_accounts,
    google_storage_bucket_iam_member.bucket_bindings,
    google_secret_manager_secret_iam_member.secret_bindings
  ]
}
