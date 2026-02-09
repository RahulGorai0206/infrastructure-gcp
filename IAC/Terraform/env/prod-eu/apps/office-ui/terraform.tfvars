service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  office-ui = {
    service_account_name = "office-ui-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_office-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_office-ui",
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
  "office-ui" = {
    service_name                  = "office-ui"
    datadog_service_name          = "office-ui"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "office-ui-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "office-ui"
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
        name = "prod_aws_office-ui"
        secret = {
          secret = "prod_aws_office-ui"
          items = {
            path    = "prod_aws_office-ui.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_office-ui"
        secret = {
          secret = "prod_eu_office-ui"
          items = {
            path    = "prod_eu_office-ui.json"
            version = "6"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-office-ui-gar/office-ui:production"
        container_name  = "office-ui"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_office-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_office-ui"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        resources = {
          cpu_idle          = true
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
            port         = 8080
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
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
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
neg-name = "prod-eu-office-ui-neg"

serverless_negs = {
  "prod-eu-office-ui-neg" = {
    cloud_run_services = ["office-ui"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-eu-office-ui-cert"
managed_certificates = {
  "prod-eu-office-ui-cert-pre-dns-cutover" = {
    domain_name              = "office-ui.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-office-ui-cert" = {
    domain_name              = "office-ui.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-office-ui-ext-lb-static-ip"
url_map_name            = "prod-eu-office-ui-ext-lb"
path_matcher_name       = "prod-eu-office-ui-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-office-ui-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-office-ui-ext-lb-forwarding-rule"

default_service_key = "office-ui"

backend_buckets = {}

backend_services = {
  "office-ui" = {
    service_name = "prod-eu-office-ui-ext-lb-backend-service"
    neg_name     = "prod-eu-office-ui-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}
