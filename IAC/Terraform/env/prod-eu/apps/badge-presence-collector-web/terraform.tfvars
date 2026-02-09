host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  badge-presence-collector-web = {
    service_account_name = "badge-presence-collector-web"
    project_level_roles  = ["roles/logging.logWriter"]
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-badge-presence-collector-eu-west3-production",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-badge-presence-collector-eu-west3-production",
    role   = "roles/storage.bucketViewer"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "badge-presence-collector-web" = {
    service_name                  = "badge-presence-collector-web"
    datadog_service_name          = "badge-presence-collector-web"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "badge-presence-collector-web@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "badge-presence-collector-web"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_badge-presence-collector-web"
        secret = {
          secret = "prod_aws_badge-presence-collector-web",
          items = {
            path    = "prod_aws_badge-presence-collector-web.json",
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_badge-presence-collector-web"
        secret = {
          secret = "prod_eu_badge-presence-collector-web",
          items = {
            path    = "prod_eu_badge-presence-collector-web.json",
            version = "16"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-web-gar/badge-presence-collector-web:production" # need a change here only
        container_name  = "rahul-badge-presence-collector-web"
        ports = {
          container_port = 4000
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_badge-presence-collector-web",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_badge-presence-collector-web",
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 4000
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
            port         = 4000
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
  Details of Serverless Neg Configurations
 *****************************************/

region   = "europe-west3"
neg-name = "prod-eu-badge-presence-collector-web-eu-west3-neg"

serverless_negs = {
  "prod-eu-badge-presence-collector-web-eu-west3-neg" = {
    cloud_run_services = ["badge-presence-collector-web"]
  },
}


/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-badge-presence-collector-web-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_managed_certificates = {
  "prod-eu-badge-presence-collector-web-pre-cutover-int-cert" = {
    domain_name              = "badge-presence-collector-internal.prod-eu.rahuldev.co"
    description              = "Certificate for the badge-presence-collector-web internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-badge-presence-collector-web-int-cert" = {
    domain_name              = "badge-presence-collector-internal.rahul.eu"
    description              = "Certificate for the badge-presence-collector-web internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

int_default_service_key = "prod-eu-badge-presence-collector-web-eu-west3"

backends = {
  "prod-eu-badge-presence-collector-web-eu-west3" = {
    serverless_neg_name = "prod-eu-badge-presence-collector-web-eu-west3-neg"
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

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-badge-presence-collector-web-cert"
managed_certificates = {
  "prod-eu-badge-presence-collector-web-cert-pre-dns-cutover" = {
    domain_name              = "badge-presence-collector.services.prod-eu.rahuldev.co" # To-Do update the hostname on confirmation
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-badge-presence-collector-web-cert" = {
    domain_name              = "badge-presence-collector.services.rahul.eu" # To-Do update the hostname on confirmation
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-badge-presence-collector-web-ext-lb-static-ip"
url_map_name            = "prod-eu-badge-presence-collector-web-ext-lb"
path_matcher_name       = "prod-eu-badge-presence-collector-web-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-badge-presence-collector-web-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-badge-presence-collector-web-ext-lb-forwarding-rule"

default_service_key = "badge-presence-collector-web"

backend_buckets = {}

backend_services = {
  "badge-presence-collector-web" = {
    service_name = "prod-eu-badge-presence-collector-web-ext-lb-backend-service"
    neg_name     = "prod-eu-badge-presence-collector-web-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}
