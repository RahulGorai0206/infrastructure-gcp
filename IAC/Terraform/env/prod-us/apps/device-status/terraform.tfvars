host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/
service_account_configs = {
  device-status = {
    service_account_name = "device-status"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_device-status",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_device-status",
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
  "device-status" = {
    service_name                  = "device-status"
    datadog_service_name          = "device-status"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "device-status@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "device-status"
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
        name = "prod_aws_device-status"
        secret = {
          secret = "prod_aws_device-status",
          items = {
            path    = "prod_aws_device-status.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_device-status"
        secret = {
          secret = "prod_us_device-status",
          items = {
            path    = "prod_us_device-status.json",
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-device-status-gar/rahul-device-status:production"
        container_name  = "rahul-device-status"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        volume_mounts = [
          {
            name       = "prod_aws_device-status",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_device-status",
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-device-status-us-east4-neg"

serverless_negs = {
  "prod-us-device-status-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["device-status"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-device-status-cert"
managed_certificates = {
  "prod-us-device-status-cert-pre-dns-cutover" = {
    domain_name              = "device-status.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-device-status-cert" = {
    domain_name              = "device-status.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-device-status-ext-lb-static-ip"
url_map_name            = "prod-us-device-status-ext-lb"
path_matcher_name       = "prod-us-device-status-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-device-status-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-device-status-ext-lb-forwarding-rule"

default_service_key = "device-status"

backend_buckets = {}

backend_services = {
  "device-status" = {
    service_name = "prod-us-device-status-ext-lb-backend-service"
    neg_name     = "prod-us-device-status-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-device-status-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-device-status-pre-cutover-int-cert" = {
    domain_name              = "device-status-internal.prod-us.rahuldev.co"
    description              = "Certificate for the device-status internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-device-status-int-cert" = {
    domain_name              = "device-status-internal.rahul.com"
    description              = "Certificate for the device-status internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

int_default_service_key = "prod-us-device-status-us-east4"

backends = {
  "prod-us-device-status-us-east4" = {
    serverless_neg_name = "prod-us-device-status-us-east4-neg"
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
