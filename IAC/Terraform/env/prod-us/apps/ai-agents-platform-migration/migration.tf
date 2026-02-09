/**
 * Migration job configuration for ai-agents-platform-migration
 * This follows the same pattern as the api migration job
 */

module "ai_agents_platform_migration" {
  source = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/cloud-run-migration-job/v1.0.5"

  project_id   = var.service_project_id
  location     = var.region
  service_name = "ai-agents-platform" # The module appends on `-migration` to the service name
  environment  = "prod-us"
  image        = "us-east4-docker.pkg.dev/rbn-development/ai-agents-platform-migration/ai-agents-platform-migration:production"


  # Environment variables
  env_vars = [
    {
      name  = "ENV_SECRETS_CONFIG_DIR"
      value = "/etc/env-secrets.d"
    }
  ]

  # Secrets configuration
  volumes = [
    {
      name = "prod_us_rahul-agent-base"
      secret = {
        secret       = "prod_us_rahul-agent-base"
        default_mode = "0400"
        items = {
          path    = "prod_us_rahul-agent-base.json"
          version = "latest"
        }
      }
    }
  ]

  volume_mounts = [
    {
      name       = "prod_us_rahul-agent-base"
      mount_path = "/etc/env-secrets.d/20_secrets"
    }
  ]

  # Resource configuration
  limits = {
    cpu    = "2000m"
    memory = "2Gi"
  }

  # Job execution configuration
  timeout = "43200s" # 12 hours

  # VPC access configuration
  vpc_access = {
    egress = "PRIVATE_RANGES_ONLY"
    network_interfaces = {
      network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
      subnetwork = "projects/rahul-management/regions/${var.region}/subnetworks/prod-us-vpc-access-pvt-${var.region}-subnet"
    }
  }

  # Service account configuration
  service_account_email = "ai-agents-platform-migration@${var.service_project_id}.iam.gserviceaccount.com"

  # Access control (allow service account to invoke the job)
  invoker_members = [
    "serviceAccount:ai-agents-platform-migration@${var.service_project_id}.iam.gserviceaccount.com"
  ]

  # Labels
  labels = {
    team        = "platform"
    cost-center = "engineering"
    purpose     = "migration"
  }
}
