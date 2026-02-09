/**
 * The migration job inherits the same secrets and permissions as the federation-visit
 * Image and arguments can be overridden at runtime via Cloud Console
 */

module "federation_visit_migration" {
  source       = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"
  project_id   = var.service_project_id
  location     = "europe-west3"
  service_name = "federation-visit"
  environment  = "prod-eu"
  image        = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-visit-gar/federation-visit:production-migration"

  container_command = []
  argument          = []

  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  volumes       = var.cloud_run["federation-visit"].volumes
  volume_mounts = var.cloud_run["federation-visit"].containers[0].volume_mounts

  limits = {
    cpu    = "1000m"
    memory = "512Mi"
  }

  timeout     = "1800s"
  task_count  = 1
  parallelism = 1

  vpc_access            = var.cloud_run["federation-visit"].vpc_access
  service_account_email = var.cloud_run["federation-visit"].service_account

  invoker_members = [
    "serviceAccount:${var.cloud_run["federation-visit"].service_account}"
  ]

  labels = {
    env         = "prod-eu"
    cost-center = "engineering"
    purpose     = "migration"
    service     = "federation-visit"
  }
  depends_on = [
    module.service_accounts,
    google_pubsub_topic_iam_member.topic_bindings_01,
    google_pubsub_topic_iam_member.topic_bindings_02,
    google_secret_manager_secret_iam_member.secret_bindings_01,
    google_secret_manager_secret_iam_member.secret_bindings_02
  ]
}
