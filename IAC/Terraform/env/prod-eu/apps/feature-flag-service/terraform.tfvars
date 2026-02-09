service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  feature-flag-service = {
    service_account_name = "feature-flag-service-sa"
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_feature-flag-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_feature-flag-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "feature-flag-service" = {
    service_name                  = "feature-flag-service"
    datadog_service_name          = "feature-flag-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "feature-flag-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "feature-flag-service"
    }
    volumes = [
      {
        name = "prod_aws_feature-flag-service"
        secret = {
          secret = "prod_aws_feature-flag-service"
          items = {
            path    = "prod_aws_feature-flag-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_feature-flag-service"
        secret = {
          secret = "prod_eu_feature-flag-service"
          items = {
            path    = "prod_eu_feature-flag-service.json"
            version = "4"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-feature-flag-service-gar/feature-flag-service:production"
        container_name  = "feature-flag-service"
        ports = {
          container_port = 4242
          name           = "http1"
        }
        container_command = null
        container_args    = null
        env_vars = {
        }
        volume_mounts = [
          {
            name       = "prod_aws_feature-flag-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_feature-flag-service"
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
            port         = 4242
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
            port         = 4242
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "europe-west3"
neg-name = "prod-eu-feature-flag-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-feature-flag-service-eu-west3-neg" = {
    cloud_run_services = ["feature-flag-service"]
  }
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-feature-flag-service-cert"
managed_certificates = {
  "prod-eu-feature-flag-service-cert-pre-dns-cutover" = {
    domain_name              = "flags.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-feature-flag-service-cert" = {
    domain_name              = "flags.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-feature-flag-service-ext-lb-static-ip"
url_map_name            = "prod-eu-feature-flag-service-ext-lb"
path_matcher_name       = "prod-eu-feature-flag-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-feature-flag-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-feature-flag-service-ext-lb-forwarding-rule"

default_service_key = "feature-flag-service"

backend_buckets = {}

backend_services = {
  "feature-flag-service" = {
    service_name = "prod-eu-feature-flag-service-ext-lb-backend-service"
    neg_name     = "prod-eu-feature-flag-service-eu-west3-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-feature-flag-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_managed_certificates = {
  "prod-eu-feature-flag-service-pre-cutover-int-cert" = {
    domain_name              = "flags-internal.prod-eu.rahuldev.co"
    description              = "Certificate for the feature-flag-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-feature-flag-service-int-cert" = {
    domain_name              = "flags-internal.rahul.eu"
    description              = "Certificate for the feature-flag-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

int_default_service_key = "prod-eu-feature-flag-service-eu-west3"

backends = {
  "prod-eu-feature-flag-service-eu-west3" = {
    serverless_neg_name = "prod-eu-feature-flag-service-eu-west3-neg"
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
