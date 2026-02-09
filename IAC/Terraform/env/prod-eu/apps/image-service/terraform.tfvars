/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

service_account_configs = {
  image-service = {
    service_account_name = "image-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_image-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_image-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-images-eu-west3",
    role   = "roles/storage.objectUser"
  }
}

cloud_run = {
  "image-service" = {
    service_name                  = "image-service"
    datadog_service_name          = "image-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "image-service@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "image-service"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_image-service"
        secret = {
          secret = "prod_aws_image-service"
          items = {
            path    = "prod_aws_image-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_image-service"
        secret = {
          secret = "prod_eu_image-service"
          items = {
            path    = "prod_eu_image-service.json"
            version = "9"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-image-service-gar/image-service:production"
        container_name  = "image-service"
        ports = {
          container_port = 4977
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "prod_aws_image-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_image-service"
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 7
    }
  }
}
/******************************************
  Serverless NEG configs --
*******************************************/

region   = "europe-west3"
neg-name = "prod-eu-image-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-image-service-eu-west3-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["image-service"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-image-service-cert"
managed_certificates = {
  "prod-eu-image-service-cert-pre-dns-cutover" = {
    domain_name              = "images.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-image-service-cert" = {
    domain_name              = "images.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-image-service-ext-lb-static-ip"
url_map_name            = "prod-eu-image-service-ext-lb"
path_matcher_name       = "prod-eu-image-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-image-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-image-service-ext-lb-forwarding-rule"

default_service_key = "image-service"

backend_buckets = {}

backend_services = {
  "image-service" = {
    service_name = "prod-eu-image-service-ext-lb-backend-service"
    neg_name     = "prod-eu-image-service-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}


# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  gcp-rahul-image-service-production = {
    app_name           = "gcp-rahul-image-service-prod-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "gcp-rahul-image-service-produ-eu"
      region      = "eu-west3"
    }
    retention_policy = null
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-image-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_managed_certificates = {
  "prod-eu-image-service-pre-cutover-int-cert" = {
    domain_name              = "images-internal.prod-eu.rahuldev.co"
    description              = "Certificate for the image-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-image-service-int-cert" = {
    domain_name              = "images-internal.rahul.eu"
    description              = "Certificate for the image-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

int_default_service_key = "prod-eu-image-service-eu-west3"

backends = {
  "prod-eu-image-service-eu-west3" = {
    serverless_neg_name = "prod-eu-image-service-eu-west3-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 10,
        paths    = ["/*"]
      }
    ]
  }
}
