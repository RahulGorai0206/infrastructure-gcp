service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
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
    secret_name = "prod_eu_notification-registration-service",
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
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "notification-registration-svc@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "notification-registration-service"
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
        name = "prod_aws_notification-registration-service"
        secret = {
          secret = "prod_aws_notification-registration-service"
          items = {
            path    = "prod_aws_notification-registration-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_notification-registration-service"
        secret = {
          secret = "prod_eu_notification-registration-service"
          items = {
            path    = "prod_eu_notification-registration-service.json"
            version = "4"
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
            name       = "prod_eu_notification-registration-service"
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
      max_instance_count = 6
    }
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "europe-west3"
neg-name = "prod-eu-notification-registration-service-neg"

serverless_negs = {
  "prod-eu-notification-registration-service-neg" = {
    cloud_run_services = ["notification-registration-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-notification-registration-service-cert"
managed_certificates = {
  "prod-eu-notification-reg-svc-cert-pre-dns-cutover" = {
    domain_name              = "notification-registration.services.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
    map_entry_name           = "prod-eu-notifi-reg-svc-rahuldev-co-map-entry"
  },
  "prod-eu-notification-registration-service-cert" = {
    domain_name              = "notification-registration.services.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
    map_entry_name           = "prod-eu-notifi-reg-svc-rahul-eu-map-entry"
  }
}

address_name            = "prod-eu-notification-reg-svc-ext-lb-static-ip"
url_map_name            = "prod-eu-notification-reg-svc-ext-lb"
path_matcher_name       = "prod-eu-notification-reg-svc-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-notification-reg-svc-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-notification-reg-svc-ext-lb-forwarding-rule"

default_service_key = "notification-registration-service"

backend_buckets = {}

backend_services = {
  "notification-registration-service" = {
    service_name = "prod-eu-notification-reg-svc-ext-lb-backend-svc"
    neg_name     = "prod-eu-notification-registration-service-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-notification-registration-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_managed_certificates = {
  "prod-eu-notification-reg-svc-pre-cutover-int-cert" = {
    domain_name              = "notification-registration-int.prod-eu.rahuldev.co"
    description              = "Certificate for the notification-registration-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-notification-registration-service-int-cert" = {
    domain_name              = "notification-registration-int.rahul.eu"
    description              = "Certificate for the notification-registration-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

int_default_service_key = "prod-eu-notification-registration-service-eu-west3"

backends = {
  "prod-eu-notification-registration-service-eu-west3" = {
    serverless_neg_name = "prod-eu-notification-registration-service-neg"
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
