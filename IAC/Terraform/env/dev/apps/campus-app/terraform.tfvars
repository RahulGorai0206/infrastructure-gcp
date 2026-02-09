/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-campus-app-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "campus-app",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  campus-app = {
    service_account_name = "campus-app"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_campus-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_campus-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "campus-app" = {
    service_name                  = "dev-campus-app-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "campus-app"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "campus-app@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "campus-app"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_campus-app"
        secret = { secret = "staging_aws_campus-app",
        items = { path = "staging_aws_campus-app.json", version = "1" } }
      },
      {
        name = "staging_campus-app"
        secret = { secret = "staging_campus-app",
        items = { path = "staging_campus-app.json", version = "9" } }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-campus-app-gar/campus-app:staging"
        container_name  = "rahul-campus-app"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        # container_command = ["supervisord"]
        # container_args    = ["/app/supervisord.conf"]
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
          { name = "staging_aws_campus-app",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_campus-app",
          mount_path = "/etc/env-secrets.d/20_secrets" }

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
          initial_delay_seconds = 20
          timeout_seconds       = 30
          period_seconds        = 30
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
      max_instance_count = 4
    }
  }
}


/******************************************
  Details of Google Managed certs
 *****************************************/

host_project_id  = "rahul-management"
certificate_name = "dev-campus-app-cert"
domain_names = [
  "campus.rahuldev.co",
]
location = "global"

/******************************************
  Details of Serverless Neg configurations
 *****************************************/

region   = "us-east4"
neg-name = "dev-campus-app-us-east4-neg"

serverless_negs = {
  "dev-campus-app-us-east4-neg" = {
    cloud_run_services = ["dev-campus-app-us-east4-cr"]
  }
}

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "campus-app"
certificate_map_name = "dev-campus-app-cert-map"
backend_services = {
  "campus-app" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-campus-app-us-east4-neg"
  }
}
default_backend_key = "campus-app"
routing_rules = [
  {
    hostnames           = ["campus.rahuldev.co"]
    default_backend_key = "campus-app"
    path_rules = [
      # {
      #   source_paths  = ["/"]
      #   redirect_path = ""
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

/******************************************
  Details of cloud flare configurations
 *****************************************/

cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
