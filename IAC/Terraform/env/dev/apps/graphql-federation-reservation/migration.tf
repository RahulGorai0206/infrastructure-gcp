/**
 * Migration job configuration for graphql-federation-reservation
 * This replaces the AWS SNS + Kubernetes job migration system
 *
 * The migration job inherits the same secrets and permissions as the graphql-federation-reservation
 */

module "graphql_federation_reservation_migration" {
  source = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"

  project_id   = var.service_project_id
  location     = var.region
  service_name = "graphql-federation-reservation"
  environment  = "dev"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:master-013ac51bb"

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
  volumes       = var.cloud_run["graphql-federation-reservation"].volumes
  volume_mounts = var.cloud_run["graphql-federation-reservation"].containers[0].volume_mounts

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
  vpc_access = var.cloud_run["graphql-federation-reservation"].vpc_access

  # Inherit service account from the main application configuration
  service_account_email = var.cloud_run["graphql-federation-reservation"].service_account

  # Access control (allow service account to invoke the job)
  invoker_members = [
    "serviceAccount:${var.cloud_run["graphql-federation-reservation"].service_account}"
  ]

  # Labels
  labels = {
    team        = "platform"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "graphql-federation-reservation"
  }
}
