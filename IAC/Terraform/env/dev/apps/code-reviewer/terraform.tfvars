/******************************************
  Details of Artifact Repository
*******************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-code-reviewer-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "Docker Images for Code Reviewer"
    labels = {
      environment = "dev",
      purpose     = "code-reviewer",
      region      = "us-east4"
    }
  }
}

/******************************************
  Service Account Configuration
*******************************************/

service_account_configs = {
  code-reviewer = {
    service_account_name = "code-reviewer",
    project_level_roles  = ["roles/aiplatform.user"]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "code-reviewer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_code-reviewer_config_certs_github__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_code-reviewer_config_certs_github__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Cloud Run Configuration
*******************************************/

cloud_run = {
  "code-reviewer" = {
    service_name                  = "dev-code-reviewer-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "code-reviewer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "code-reviewer@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_ALL"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "code-reviewer"
    }
    volumes = [
      {
        name = "code-reviewer"
        secret = {
          secret = "code-reviewer"
          items = {
            path    = "code-reviewer.json"
            version = "latest"
          }
        }
      },
      {
        name = "github-config-pem"
        secret = { secret = "staging_code-reviewer_config_certs_github__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "github-config-cer"
        secret = { secret = "staging_code-reviewer_config_certs_github__cer",

        items = { path = "cert.cer", version = "latest" } }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-code-reviewer-gar/code-reviewer:latest"
        container_name  = "code-reviewer"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "code-reviewer"
            mount_path = "/etc/env-secrets.d/secrets1"
          },
          {
            name       = "github-config-pem"
            mount_path = "/app/config/github-config-pem"
          },
          {
            name       = "github-config-cer"
            mount_path = "/app/config/github-config-cer"
          },
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 3
    }
  }
}

/******************************************
  Secret Manager Configurations
*******************************************/

secret_manager = {
  code-reviewer = {
    id = "code-reviewer"
    labels = {
      environment = "dev"
    }
  }
}
