host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_badge-presence-collector-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-badge-presence-collector-us-east4-production",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-badge-presence-collector-us-east4-production",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "badge-presence-collector-web@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "badge-presence-collector-web"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_badge-presence-collector-web"
        secret = {
          secret = "prod_aws_badge-presence-collector-web",
          items = {
            path    = "prod_aws_badge-presence-collector-web.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_badge-presence-collector-web"
        secret = {
          secret = "prod_us_badge-presence-collector-web",
          items = {
            path    = "prod_us_badge-presence-collector-web.json",
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-badge-presence-collector-web-gar/badge-presence-collector-web:production"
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
            name       = "prod_us_badge-presence-collector-web",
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
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-badge-presence-collector-web-us-east4-neg"

serverless_negs = {
  "prod-us-badge-presence-collector-web-us-east4-neg" = {
    cloud_run_services = ["badge-presence-collector-web"]
  },
}


/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-badge-presence-collector-web-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-badge-presence-collector-web-services-pre-cutover" = {
    domain_name              = "badge-presence-collector.services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-badge-presence-collector-web-services" = {
    domain_name              = "badge-presence-collector.services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

int_default_service_key = "prod-us-badge-presence-collector-web-us-east4"

backends = {
  "prod-us-badge-presence-collector-web-us-east4" = {
    serverless_neg_name = "prod-us-badge-presence-collector-web-us-east4-neg"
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

certificate_name = "prod-us-badge-presence-collector-web-cert"

int_managed_certificates = {
  "prod-us-badge-presence-collector-web-pre-cutover-int-cert" = {
    domain_name              = "badge-presence-collector-internal.prod-us.rahuldev.co"
    description              = "Certificate for the badge-presence-collector-web internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-badge-presence-collector-web-int-cert" = {
    domain_name              = "badge-presence-collector-internal.rahul.com"
    description              = "Certificate for the badge-presence-collector-web internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}
address_name            = "prod-us-badge-presence-collector-web-ext-lb-static-ip"
url_map_name            = "prod-us-badge-presence-collector-web-ext-lb"
path_matcher_name       = "prod-us-badge-presence-collector-web-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-badge-presence-collector-web-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-badge-presence-collector-web-ext-lb-forwarding-rule"

default_service_key = "badge-presence-collector-web"

backend_buckets = {}

backend_services = {
  "badge-presence-collector-web" = {
    service_name = "prod-us-badge-presence-collector-web-ext-lb-backend-service"
    neg_name     = "prod-us-badge-presence-collector-web-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
