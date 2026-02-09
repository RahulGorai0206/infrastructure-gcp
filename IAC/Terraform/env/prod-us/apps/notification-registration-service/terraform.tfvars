service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  notification-registration-service = {
    service_account_name = "notification-registration-svc"
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_notification-registration-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_notification-registration-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "notification-registration-service" = {
    service_name                  = "notification-registration-service"
    datadog_service_name          = "notification-registration-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "notification-registration-svc@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "notification-registration-service"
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
        name = "prod_aws_notification-registration-service"
        secret = {
          secret = "prod_aws_notification-registration-service"
          items = {
            path    = "prod_aws_notification-registration-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_notification-registration-service"
        secret = {
          secret = "prod_us_notification-registration-service"
          items = {
            path    = "prod_us_notification-registration-service.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/notification-registration-service/notification-registration-service:production"
        container_name  = "notification-registration-service"
        ports = {
          container_port = 54338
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
            name       = "prod_aws_notification-registration-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_notification-registration-service"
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-notification-registration-service-us-east4-neg"

serverless_negs = {
  "prod-us-notification-registration-service-us-east4-neg" = {
    cloud_run_services = ["notification-registration-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-notification-registration-service-cert"
managed_certificates = {
  "prod-us-notification-reg-svc-cert-pre-dns-cutover" = {
    domain_name              = "notification-registration.services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
    map_entry_name           = "prod-us-notifi-reg-svc-rahuldev-co-map-entry"
  },
  "prod-us-notification-registration-service-cert" = {
    domain_name              = "notification-registration.services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
    map_entry_name           = "prod-us-notifi-reg-svc-rahul-com-map-entry"
  }
}

address_name            = "prod-us-notification-reg-svc-ext-lb-static-ip"
url_map_name            = "prod-us-notification-reg-svc-ext-lb"
path_matcher_name       = "prod-us-notification-reg-svc-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-notification-reg-svc-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-notification-reg-svc-ext-lb-forwarding-rule"

default_service_key = "notification-registration-service"

backend_buckets = {}

backend_services = {
  "notification-registration-service" = {
    service_name = "prod-us-notification-reg-svc-ext-lb-backend-svc"
    neg_name     = "prod-us-notification-registration-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-notification-registration-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-notification-reg-svc-pre-cutover-int-cert" = {
    domain_name              = "notification-registration-int.prod-us.rahuldev.co"
    description              = "Certificate for the notification-registration-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-notification-registration-service-int-cert" = {
    domain_name              = "notification-registration-int.rahul.com"
    description              = "Certificate for the notification-registration-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

int_default_service_key = "prod-us-notification-registration-service-us-east4"

backends = {
  "prod-us-notification-registration-service-us-east4" = {
    serverless_neg_name = "prod-us-notification-registration-service-us-east4-neg"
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
