module "cloud_run_v2" {
  source = "../../../../modules/cloud-run"

  project_id                    = "rbn-development"
  service_name                  = "one-password-scim"
  location                      = "us-east4"
  create_service_account        = false
  service_account               = module.service_account.email
  cloud_run_deletion_protection = false
  ingress                       = "INGRESS_TRAFFIC_ALL"
  service_labels = {
    env     = "dev"
    purpose = "1password-scim-bridge"
  }

  volumes = [
    {
      name = "credentials"
      secret = {
        secret = "1password_scimsession"
        items = {
          path    = "scimsession"
          version = "latest"
        }
      }
    }
  ]

  containers = [
    {
      container_name  = "scim"
      container_image = "1password/scim:v2.9.13"
      ports = {
        container_port = 3002
        name           = "http1"
      }
      depends_on_container = ["redis"]
      env_vars = {
        "SCIM_PORT" = "3002"
      }
      volume_mounts = [
        {
          name       = "credentials"
          mount_path = "/home/opuser/.op"
        }
      ]
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    },
    {
      container_name  = "redis"
      container_image = "redis"
      container_args = [
        "--maxmemory", "256mb",
        "--maxmemory-policy", "volatile-lru",
        "--save", ""
      ]
      resources = {
        cpu_idle          = true
        startup_cpu_boost = false
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
      startup_probe = {
        initial_delay_seconds = 5
        timeout_seconds       = 2
        period_seconds        = 20
        failure_threshold     = 5
        tcp_socket = {
          port = 6379
        }
      }
    }
  ]

  max_instance_request_concurrency = "80"
  template_scaling = {
    min_instance_count = 1
    max_instance_count = 1
  }
  members                   = []
  datadog_enabled           = false
  enable_prometheus_sidecar = false
  depends_on                = [module.service_account, google_secret_manager_secret_iam_member.secret_binding]
}
