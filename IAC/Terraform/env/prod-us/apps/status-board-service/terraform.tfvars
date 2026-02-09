service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  status-board-service = {
    service_account_name = "status-board-service-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_status-board-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_status-board-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "status-board-service" = {
    service_name                  = "status-board-service"
    datadog_service_name          = "status-board-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "status-board-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "status-board-service"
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
        name = "prod_aws_status-board-service"
        secret = {
          secret = "prod_aws_status-board-service"
          items = {
            path    = "prod_aws_status-board-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_status-board-service"
        secret = {
          secret = "prod_us_status-board-service"
          items = {
            path    = "prod_us_status-board-service.json"
            version = "latest"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-status-board-service-gar/status-board-service:production"
        container_name  = "status-board-service"
        ports = {
          container_port = 8081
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
            name       = "prod_aws_status-board-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_status-board-service"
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
            port         = 8081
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
            port         = 8081
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }

  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-status-board-service-us-east4-neg"

serverless_negs = {
  "prod-us-status-board-service-us-east4-neg" = {
    cloud_run_services = ["status-board-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-status-board-service-cert"
managed_certificates = {
  "prod-us-status-board-service-cert-pre-dns-cutover" = {
    domain_name              = "boards.services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-status-board-service-cert" = {
    domain_name              = "boards.services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-status-board-service-ext-lb-static-ip"
url_map_name            = "prod-us-status-board-service-ext-lb"
path_matcher_name       = "prod-us-status-board-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-status-board-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-status-board-service-ext-lb-forwarding-rule"

default_service_key = "status-board-service"

backend_buckets = {}

backend_services = {
  "status-board-service" = {
    service_name = "prod-us-status-board-service-ext-lb-backend-service"
    neg_name     = "prod-us-status-board-service-us-east4-neg"
    neg_region   = "us-east4"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }
    route_rules = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-status-board-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-status-board-pre-cutover-int-cert" = {
    domain_name              = "boards-internal.services.prod-us.rahuldev.co"
    description              = "Certificate for the status-board-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-status-board-int-cert" = {
    domain_name              = "boards-internal.services.rahul.com"
    description              = "Certificate for the status-board-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

int_default_service_key = "prod-us-status-board-service-us-east4"

backends = {
  "prod-us-status-board-service-us-east4" = {
    serverless_neg_name = "prod-us-status-board-service-us-east4-neg"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }
    route_rules = [
      {
        priority = 10,
        paths    = ["/*"]
      }
    ]
  }
}
