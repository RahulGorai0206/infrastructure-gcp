service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  janus-ui = {
    service_account_name = "janus-ui-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_janus-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_janus-ui",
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
  "janus-ui" = {
    service_name                  = "janus-ui"
    datadog_service_name          = "janus-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "janus-ui-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "janus-ui"
    }
    volumes = [
      {
        name = "prod_aws_janus-ui"
        secret = {
          secret = "prod_aws_janus-ui"
          items = {
            path    = "prod_aws_janus-ui.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_janus-ui"
        secret = {
          secret = "prod_us_janus-ui"
          items = {
            path    = "prod_us_janus-ui.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-janus-ui-gar/janus-ui:production"
        container_name  = "janus-ui"
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_janus-ui"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_janus-ui"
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
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-janus-ui-neg"

serverless_negs = {
  "prod-us-janus-ui-neg" = {
    cloud_run_services = ["janus-ui"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-janus-ui-cert"
managed_certificates = {
  "prod-us-janus-ui-cert-pre-dns-cutover" = {
    domain_name              = "janus.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
    ttl                      = 1
  },
  "prod-us-janus-ui-cert" = {
    domain_name              = "janus.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "prod-us-janus-ui-ext-lb-static-ip"
url_map_name            = "prod-us-janus-ui-ext-lb"
path_matcher_name       = "prod-us-janus-ui-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-janus-ui-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-janus-ui-ext-lb-forwarding-rule"

default_service_key = "janus-ui"

backend_buckets = {}

backend_services = {
  "janus-ui" = {
    service_name = "prod-us-janus-ui-ext-lb-backend-service"
    neg_name     = "prod-us-janus-ui-neg"
    neg_region   = "us-east4"
    route_rules  = []
    iap = {
      enabled              = true
      oauth2_client_id     = "prod_us_oauth2_client_id"
      oauth2_client_secret = "prod_us_oauth2_secret_id"
    }
  }
}

# ------------------------------------------------------------------
# OAuth - IAM configurations
# ------------------------------------------------------------------

iap_authorized_groups = [
  "janusprod@rahul.com"
]
iap_backend_service_name = "prod-us-janus-ui-ext-lb-backend-service"

# ------------------------------------------------------------------
# Secret manager configs
# ------------------------------------------------------------------

secret_manager = {
  secret_manager_01 = {
    id = "prod_us_oauth2_client_id"
    labels = {
      env    = "prod-us",
      region = "us-east4"
    }
  },
  secret_manager_02 = {
    id = "prod_us_oauth2_secret_id"
    labels = {
      env    = "prod-us",
      region = "us-east4"
    }
  },
}
