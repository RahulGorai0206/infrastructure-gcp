/**
 * The migration job inherits the same secrets and permissions as the api-apps service
 * Image and arguments can be overridden at runtime via Cloud Console
 */

module "federation_inventory_migration" {
  source = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"

  project_id   = var.service_project_id
  location     = "europe-west3"
  service_name = "federation-inventory"
  environment  = "prod-eu"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-inventory-gar/rahul-graphql-inventory:production"

  container_command = []
  argument          = ["/bin/bash", "-c", "cd /app && TIMEOUT=30m && timeout \"$TIMEOUT\" yarn workspace inventory-service migration:run && exit $?"]

  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  volumes       = var.cloud_run["federation-inventory"].volumes
  volume_mounts = var.cloud_run["federation-inventory"].containers[0].volume_mounts

  limits = {
    cpu    = "1000m"
    memory = "512Mi"
  }

  timeout     = "1800s"
  task_count  = 1
  parallelism = 1

  vpc_access = var.cloud_run["federation-inventory"].vpc_access

  service_account_email = var.cloud_run["federation-inventory"].service_account

  # Access control (allow service account to invoke the job)
  invoker_members = [
    "serviceAccount:${var.cloud_run["federation-inventory"].service_account}"
  ]

  # Labels
  labels = {
    env         = "prod-eu"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "federation-inventory"
  }

  depends_on = [
    module.service_accounts,
    google_secret_manager_secret_iam_member.secret_bindings
  ]
}
