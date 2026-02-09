host_project_id                  = "rahul-management"
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Registry
*******************************************/

repo = {
  dev-us-east4-oauth-service-gar = {
    repo_name   = "dev-us-east4-oauth-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "oauth-service",
      region      = "us-east4"
    }
  }
}


cloud_run = {
  "oauth-service" = {
    service_name                  = "dev-oauth-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "oauth-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "oauth-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "oauth-service"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }

    volumes = [
      {
        name = "staging_aws_oauth-service"
        secret = {
          secret = "staging_aws_oauth-service"
          items = {
            path    = "staging_aws_oauth-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_oauth-service"
        secret = {
          secret = "staging_oauth-service"
          items = {
            path    = "staging_oauth-service.json"
            version = "13"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-oauth-service-gar/oauth-service@sha256:9b0e793756885053404b7f96e6c11ebb0466f16a886f5a10598f5900bb9d84ac"
        container_name  = "oauth-service"
        ports = {
          container_port = 8099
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
            name       = "staging_aws_oauth-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_oauth-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8099
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8099
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg-name = "dev-oauth-service-us-east4-neg"

serverless_negs = {
  "dev-oauth-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-oauth-service-us-east4-cr"] # supply respective cloud run services
  },
}

service_account_configs = {
  oauth-service = {
    service_account_name = "oauth-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_oauth-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_oauth-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


/******************************************
  Details of Google Managed Certs
*******************************************/

certificate_name = "dev-oauth-service-cert"
domain_names = [
  "auth.rahuldev.co",
]
location = "global"

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "oauth-service"
certificate_map_name = "dev-oauth-service-cert-map"
backend_services = {
  "oauth-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-oauth-service-us-east4-neg"
  },
}
default_backend_key = "oauth-service"
routing_rules = [
  {
    hostnames           = ["auth.rahuldev.co"]
    default_backend_key = "oauth-service"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
