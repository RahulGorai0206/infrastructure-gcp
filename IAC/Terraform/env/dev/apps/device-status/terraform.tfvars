service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  dev-us-east4-device-status-gar = {
    repo_name   = "dev-us-east4-device-status-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "device-status",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# IAM configs ---
# ----------------------------------------------------
service_account_configs = {
  device-status = {
    service_account_name = "device-status"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_device-status",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_device-status",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


# ----------------------------------------------------
# Cloud Run Configs ---
# ----------------------------------------------------
cloud_run = {
  "device-status" = {
    service_name                  = "dev-device-status-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "device-status"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "device-status@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "device-status"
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
        name = "staging_aws_device-status"
        secret = {
          secret = "staging_aws_device-status"
          items = {
            path    = "staging_aws_device-status.json"
            version = "2"
          }
        }
      },
      {
        name = "staging_device-status"
        secret = {
          secret = "staging_device-status"
          items = {
            path    = "staging_device-status.json"
            version = "14"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-device-status-gar/rahul-device-status:staging-3222938"
        container_name  = "rahul-device-status"
        ports = {
          container_port = 8080
          name           = "http1"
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
            name       = "staging_aws_device-status"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_device-status"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 240
          period_seconds        = 240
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
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-device-status-us-east4-neg"

serverless_negs = {
  "dev-device-status-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-device-status-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-device-status-cert"
domain_names = [
  "device-status.rahuldev.co",
]
location = "global"

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "device-status"
certificate_map_name = "dev-device-status-cert-map"
backend_services = {
  "device-status" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-device-status-us-east4-neg"
  },
}
default_backend_key = "device-status"
routing_rules = [
  {
    hostnames           = ["device-status.rahuldev.co"]
    default_backend_key = "device-status"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "device-status"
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
  "dev-device-status-us-east4-int-cert" = {
    domain_name = "device-status-internal.rahuldev.co"
    description = "Certificate for the device-status internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-device-status-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-device-status-us-east4" = {
    serverless_neg_name = "dev-device-status-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["device-status-internal.rahuldev.co"]
    path_matcher = "dev-device-status-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-device-status-us-east4"
      },
    ]
  },
]
labels = {
  environment = "dev"
}
