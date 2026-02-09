locals {
  service_project_id               = "rbn-development"
  host_project_id                  = "rahul-management"
  cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
  location                         = "us-east4"
  domain_names                     = ["sysops-test.rahuldev.co"]
}

module "rahul_service" {
  source = "git::https://github.com/rahul/terraform-modules.git?ref=gcp/rahul-service/v4.0.0"

  service_name    = "sysops-test"
  project_id      = local.service_project_id
  host_project_id = local.host_project_id
  location        = local.location

  enable_vpc_access = true

  cloud_run_config = {
    scaling = {
      min_instance_count = 0
      max_instance_count = 4
    }
    containers = [
      {
        image = "us-docker.pkg.dev/cloudrun/container/hello:latest"

        ports = {
          container_port = 8080
        }

        # Just testing to make sure secrets permissiosn work without loading test ones
        secrets = [
          {
            secret_name = "staging_aws_badge-presence-collector-web"
            mount_path  = "/etc/env-secrets.d/01_secrets/staging_aws_badge-presence-collector-web.json"
          },
          {
            secret_name = "staging_badge-presence-collector-web"
            mount_path  = "/etc/env-secrets.d/20_secrets/staging_badge-presence-collector-web.json"
          }
        ]
      }
    ]
  }
}
