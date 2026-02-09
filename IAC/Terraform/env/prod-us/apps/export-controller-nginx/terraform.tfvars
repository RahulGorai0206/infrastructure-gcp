service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_export-controller-nginx",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-controller-nginx-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "export-controller-nginx"
    }
    volumes = [
      {
        name = "prod_aws_export-controller-nginx"
        secret = {
          secret = "prod_aws_export-controller-nginx"
          items = {
            path    = "prod_aws_export-controller-nginx.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_export-controller-nginx"
        secret = {
          secret = "prod_us_export-controller-nginx"
          items = {
            path    = "prod_us_export-controller-nginx.json"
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
            name       = "prod_us_export-controller-nginx"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }

  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-export-controller-nginx-us-east4-neg"

serverless_negs = {
  "prod-us-export-controller-nginx-us-east4-neg" = {
    cloud_run_services = ["export-controller-nginx"]
  },
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-export-controller-nginx-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-export-controller-nginx-pre-cutover-int-cert" = {
    domain_name              = "export-controller-nginx.prod-us.rahuldev.co"
    description              = "Certificate for the export-controller-nginx internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-export-controller-nginx-int-cert" = {
    domain_name              = "export-controller-nginx.rahul.com"
    description              = "Certificate for the export-controller-nginx internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  },
  "prod-us-export-controller-api-pre-cutover-int-cert" = {
    domain_name              = "exports-api-production.prod-us.rahuldev.co"
    description              = "Certificate for the export-controller-nginx internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-export-controller-api-int-cert" = {
    domain_name              = "exports-api-production.rahul.com"
    description              = "Certificate for the export-controller-nginx internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-export-controller-nginx-us-east4"

backends = {
  "prod-us-export-controller-nginx-us-east4" = {
    serverless_neg_name = "prod-us-export-controller-nginx-us-east4-neg"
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
