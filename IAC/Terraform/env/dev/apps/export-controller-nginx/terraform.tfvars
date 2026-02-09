/******************************************
  Details of export-controller-nginx Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-export-controller-nginx-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "export-controller-nginx",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  export-controller-nginx = {
    service_account_name = "export-controller-nginx"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_export-controller-nginx",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_aws_export-controller-nginx",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "projects/828407182283/secrets/staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "export-controller-nginx" = {
    service_name                  = "dev-export-controller-nginx-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "export-controller-nginx"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-controller-nginx@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "export-controller-nginx"
    }
    volumes = [
      {
        name = "staging_export-controller-nginx"
        secret = {
          secret = "staging_export-controller-nginx"
          items = {
            path    = "staging_export-controller-nginx.json"
            version = "19"
          }
        }
      },
      {
        name = "staging_aws_export-controller-nginx"
        secret = {
          secret = "staging_aws_export-controller-nginx"
          items = {
            path    = "staging_aws_export-controller-nginx.json"
            version = "1"
          }
        }
      }
    ]
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-controller-nginx-gar/export-controller-nginx:v15"
        container_name  = "export-controller-nginx"
        ports = {
          container_port = 18080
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
            name       = "staging_export-controller-nginx"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_aws_export-controller-nginx"
            mount_path = "/etc/env-secrets.d/01_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 18080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 18080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

labels = {
  environment = "dev"
}
