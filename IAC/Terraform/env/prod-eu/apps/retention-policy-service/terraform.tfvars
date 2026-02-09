host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Account
*******************************************/

service_account_configs = {
  retention-policy-service = {
    service_account_name = "retention-policy-service-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_retention-policy-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_retention-policy-service",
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
  "retention-policy-service" = {
    service_name = "retention-policy-service"
    scaling = {
      min_instance_count = 2
      max_instance_count = 6
    }
    datadog_service_name          = "retention-policy-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "retention-policy-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "retention-policy-service"
    }
    volumes = [
      {
        name = "prod_aws_retention-policy-service"
        secret = {
          secret = "prod_aws_retention-policy-service"
          items = {
            path    = "prod_aws_retention-policy-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_retention-policy-service"
        secret = {
          secret = "prod_eu_retention-policy-service"
          items = {
            path    = "prod_eu_retention-policy-service.json"
            version = "6"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-retention-policy-service-gar/retention-policy-service:production"
        container_name  = "retention-policy-service"
        ports = {
          container_port = 11432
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
            name       = "prod_aws_retention-policy-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_retention-policy-service"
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
            port         = 11432
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 11432
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 7
    }
  }
}

/******************************************
  Serverless Neg configurations
*******************************************/

region   = "europe-west3"
neg-name = "prod-eu-retention-policy-service-eu-west3-neg"

serverless_negs = {
  "prod-eu-retention-policy-service-eu-west3-neg" = {
    cloud_run_services = ["retention-policy-service"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-eu-retention-policy-service-int-lb"

network_name      = "prod-eu-main-vpc"
subnet_name       = "prod-eu-vpc-access-pvt-eu-west3-subnet"
proxy_subnet_name = "prod-eu-proxy-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

int_certificates = {
  "prod-eu-retention-policy-service-pre-cutover-int-cert" = {
    domain_name              = "retention-policy-service.prod-eu.rahuldev.co"
    description              = "Certificate for the retention-policy-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-retention-policy-service-int-cert" = {
    domain_name              = "retention-policy-service.rahul.eu"
    description              = "Certificate for the retention-policy-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}


backends = {
  "prod-eu-retention-policy-service-eu-west3" = {
    serverless_neg_name = "prod-eu-retention-policy-service-eu-west3-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  }
}
