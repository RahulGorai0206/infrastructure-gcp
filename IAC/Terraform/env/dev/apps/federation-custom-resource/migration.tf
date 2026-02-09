/**
 * Migration job configuration for federation-custom-resource
 * This replaces the AWS SNS + Kubernetes job migration system
 *
 * The migration job inherits the same secrets and permissions as the federation-custom-resource
 */

module "federation_custom_resource_migration" {
  source = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"

  project_id   = var.service_project_id
  location     = var.region
  service_name = "federation-custom-resource"
  environment  = "dev"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:staging-migration"

  # Container configuration
  # Note: Image and arguments can be overridden at runtime via Cloud Console
  container_command = []
  argument          = []

  # Environment variables
  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  # Inherit secrets from the main application configuration
  volumes       = var.cloud_run["federation-custom-resource"].volumes
  volume_mounts = var.cloud_run["federation-custom-resource"].containers[0].volume_mounts

  # Resource configuration
  limits = {
    cpu    = "1000m"
    memory = "512Mi"
  }

  # Job execution configuration
  timeout     = "1800s" # 30 minutes
  task_count  = 1
  parallelism = 1

  # Inherit VPC access from the main application configuration
  vpc_access = var.cloud_run["federation-custom-resource"].vpc_access

  # Inherit service account from the main application configuration
  service_account_email = var.cloud_run["federation-custom-resource"].service_account

  # Access control (allow service account to invoke the job)
  # invoker_members = [
  #   "serviceAccount:${var.cloud_run["federation-custom-resource"].service_account}"
  # ]

  # Labels
  labels = {
    team        = "platform"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "federation-custom-resource"
  }
  depends_on = [
    module.service_accounts,
    google_pubsub_topic_iam_member.topic_bindings,
    google_secret_manager_secret_iam_member.secret_bindings
  ]
}
