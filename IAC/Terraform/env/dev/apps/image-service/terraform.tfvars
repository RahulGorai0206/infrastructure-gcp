/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-image-service-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "image-service",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  image-service = {
    service_account_name = "image-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_image-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_image-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul",
    role   = "roles/storage.objectUser"
  }
}

cloud_run = {
  "image-service" = {
    service_name                  = "dev-image-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "image-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "image-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "image-service"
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
        name = "staging_aws_image-service"
        secret = {
          secret = "staging_aws_image-service"
          items = {
            path    = "staging_aws_image-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_image-service"
        secret = {
          secret = "staging_image-service"
          items = {
            path    = "staging_image-service.json"
            version = "19"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-image-service-gar/image-service:5.1.1"
        container_name  = "image-service"
        ports = {
          container_port = 4977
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
            name       = "staging_aws_image-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_image-service"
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
            port         = 4977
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
            port         = 4977
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 2
      max_instance_count = 5
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-image-service-us-east4-neg"

serverless_negs = {
  "dev-image-service-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-image-service-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-image-service-cert"
domain_names = [
  "images.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "image-service"
# domain               = "images.rahuldev.co"
# certificate_map_name = "dev-image-service-cert-map"
# backend_config = {
#   neg_name = "dev-image-service-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["images.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "image-service"
certificate_map_name = "dev-image-service-cert-map"
backend_services = {
  "image-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-image-service-us-east4-neg"
  },
}
default_backend_key = "image-service"
routing_rules = [
  {
    hostnames           = ["images.rahuldev.co"]
    default_backend_key = "image-service"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  gcp-rahul-image-service-staging = {
    app_name           = "gcp-rahul-image-service-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "gcp-rahul-image-service-staging"
      region      = "us-east4"
    }
    retention_policy = null
  }
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-image-service-us-east4-int-cert" = {
    domain_name = "images-internal.rahuldev.co"
    description = "Certificate for the image-service internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-image-service-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-image-service-us-east4" = {
    serverless_neg_name = "dev-image-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["images-internal.rahuldev.co"]
    path_matcher = "dev-image-service-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-image-service-us-east4"
      },
    ]
  },
]
labels = {
  environment = "dev"
}
