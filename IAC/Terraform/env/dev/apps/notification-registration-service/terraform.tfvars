service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "notification-registration-service"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "notification-registration-service",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  notification-registration-service = {
    service_account_name = "notification-registration-svc"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_notification-registration-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_notification-registration-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "notification-registration-service" = {
    service_name                  = "dev-notification-registration-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "notification-registration-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notification-registration-svc@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "notification-registration-service"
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
        name = "staging_aws_notification-registration-service"
        secret = {
          secret = "staging_aws_notification-registration-service"
          items = {
            path    = "staging_aws_notification-registration-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_notification-registration-service"
        secret = {
          secret = "staging_notification-registration-service"
          items = {
            path    = "staging_notification-registration-service.json"
            version = "11"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notification-registration-service/notification-registration-service:staging"
        container_name  = "notification-registration-service"
        ports = {
          container_port = 54338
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
            name       = "staging_aws_notification-registration-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_notification-registration-service"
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
            port         = 54338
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
            port         = 54338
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

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-notification-registration-service-us-east4-neg"

serverless_negs = {
  "dev-notification-registration-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-notification-registration-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-notification-registration-service-cert"
domain_names = [
  "notification-registration.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "notification-registration-service"
certificate_map_name = "dev-notification-registration-service-cert-map"
backend_services = {
  "notification-registration-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-notification-registration-service-us-east4-neg"
  },
}
default_backend_key = "notification-registration-service"
routing_rules = [
  {
    hostnames           = ["notification-registration.rahuldev.co"]
    default_backend_key = "notification-registration-service"
    path_rules = [
      # {
      #   paths       =  ["/"]
      #   backend_key = "notification-registration-service"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-notification-registration-service-us-east4-int-cert" = {
    domain_name = "notification-registration-service-internal.rahuldev.co"
    description = "Certificate for the notification-registration-service internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-notification-registration-svc-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-notification-registration-service-us-east4" = {
    serverless_neg_name = "dev-notification-registration-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["notification-registration-service-internal.rahuldev.co"]
    path_matcher = "dev-notification-registration-service-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-notification-registration-service-us-east4"
      },
    ]
  },
]
labels = {
  environment = "dev"
}
