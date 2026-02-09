service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  export-controller-nginx = {
    service_account_name = "export-controller-nginx-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_eu_export-controller-nginx",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_aws_export-controller-nginx",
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
  "export-controller-nginx" = {
    service_name                  = "export-controller-nginx"
    datadog_service_name          = "export-controller-nginx"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "export-controller-nginx-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "export-controller-nginx"
    }
    volumes = [
      {
        name = "prod_aws_export-controller-nginx"
        secret = {
          secret = "prod_aws_export-controller-nginx"
          items = {
            path    = "prod_aws_export-controller-nginx.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_export-controller-nginx"
        secret = {
          secret = "prod_eu_export-controller-nginx"
          items = {
            path    = "prod_eu_export-controller-nginx.json"
            version = "1"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-controller-nginx-gar/export-controller-nginx:production"
        container_name  = "export-controller-nginx"
        ports = {
          container_port = 18080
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
            name       = "prod_eu_export-controller-nginx"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_aws_export-controller-nginx"
            mount_path = "/etc/env-secrets.d/01_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 18080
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
            port         = 18080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg-name = "prod-eu-export-controller-nginx-eu-west3-neg"

serverless_negs = {
  "prod-eu-export-controller-nginx-eu-west3-neg" = {
    cloud_run_services = ["export-controller-nginx"]
  },
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

name = "prod-eu-export-controller-nginx-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-export-controller-nginx-pre-cutover-int-cert" = {
    domain_name              = "export-controller-nginx.prod-eu.rahuldev.co"
    description              = "Certificate for the export-controller-nginx internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-export-controller-nginx-int-cert" = {
    domain_name              = "export-controller-nginx.rahul.eu"
    description              = "Certificate for the export-controller-nginx internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  },
  "prod-eu-export-controller-api-pre-cutover-int-cert" = {
    domain_name              = "exports-api-production.prod-eu.rahuldev.co"
    description              = "Certificate for the export-controller-nginx internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-export-controller-api-int-cert" = {
    domain_name              = "exports-api-production.rahul.eu"
    description              = "Certificate for the export-controller-nginx internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-export-controller-nginx-eu-west3"

backends = {
  "prod-eu-export-controller-nginx-eu-west3" = {
    serverless_neg_name = "prod-eu-export-controller-nginx-eu-west3-neg"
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
