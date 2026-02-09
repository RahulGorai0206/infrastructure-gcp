service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  rooms-service = {
    service_account_name = "rooms-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_rooms-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_rooms-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_rooms-service-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "rooms-service" = {
    service_name = "rooms-service"
    scaling = {
      min_instance_count = 2
      max_instance_count = 10
    }

    datadog_service_name          = "rooms-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "rooms-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "rooms-service"
    }
    volumes = [
      {
        name = "prod_aws_rooms-service"
        secret = {
          secret = "prod_aws_rooms-service"
          items = {
            path    = "prod_aws_rooms-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_rooms-service"
        secret = {
          secret = "prod_us_rooms-service"
          items = {
            path    = "prod_us_rooms-service.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_rooms-service-mysql-ro"
        secret = {
          secret = "prod_us_rooms-service-mysql-ro"
          items = {
            path    = "prod_us_rooms-service-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-rooms-service-gar/rahul-rooms-services:production"
        container_name  = "rooms-service"
        ports = {
          container_port = 4888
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
            name       = "prod_aws_rooms-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_rooms-service"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_rooms-service-mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 4888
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
            port         = 4888
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-rooms-service-us-east4-neg"

serverless_negs = {
  "prod-us-rooms-service-us-east4-neg" = {
    cloud_run_services = ["rooms-service"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-rooms-service-cert"
managed_certificates = {
  "prod-us-rooms-service-cert-pre-dns-cutover" = {
    domain_name              = "rooms-services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-rooms-service-cert" = {
    domain_name              = "rooms-services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "prod-us-rooms-service-ext-lb-static-ip"
url_map_name            = "prod-us-rooms-service-ext-lb"
path_matcher_name       = "prod-us-rooms-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-rooms-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-rooms-service-ext-lb-forwarding-rule"

default_service_key = "rooms-service"

backend_buckets = {}

backend_services = {
  "rooms-service" = {
    service_name = "prod-us-rooms-service-ext-lb-backend-service"
    neg_name     = "prod-us-rooms-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/******************************************
  Internal Load Balancer Configuration
*******************************************/


int_managed_certificates = {
  "prod-us-rooms-service-internal-us-east4-int-cert" = {
    domain_name              = "rooms-services-internal.prod-us.rahuldev.co"
    description              = "Certificate for the rooms-service internal domain"
    create_dns_record        = true
    create_validation_record = true
  },
}

backends = {
  "prod-us-rooms-service-us-east4-int-lb" = {
    serverless_neg_name = "prod-us-rooms-service-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 10
        paths    = ["/*"]
      }
    ]
  }
}



labels = {
  environment = "prod-us"
}
network_self_link       = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link        = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
int_default_service_key = "prod-us-rooms-service-us-east4-int-lb"

int_lb_name = "prod-us-rooms-service-us-east4-int-lb"
