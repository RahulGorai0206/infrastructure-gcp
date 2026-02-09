service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  action-service = {
    service_account_name = "action-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_action-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_action-service",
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
  "action-service" = {
    service_name                  = "action-service"
    datadog_service_name          = "action-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "action-service@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "action-service"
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
        name = "prod_aws_action-service"
        secret = {
          secret = "prod_aws_action-service",
          items = {
            path    = "prod_aws_action-service.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_action-service"
        secret = {
          secret = "prod_us_action-service",
          items = {
            path    = "prod_us_action-service.json",
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-action-service-gar/rahul-action-service:production"
        container_name  = "rahul-action-service"
        ports = {
          container_port = 8690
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
            memory = "1Gi"
          }
        }
        volume_mounts = [
          { name       = "prod_us_action-service",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "prod_aws_action-service",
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
            port         = 8690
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
            port         = 8690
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
  Details of Secret Manager
 *****************************************/

secret_manager = {
  prod_us_action-service_dashboard-url = {
    id = "prod_us_action-service-dashboard-url"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_action-service_slack-signing-token = {
    id = "prod_us_action-service-slack-signing-token"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_action-service_slack-verification-token = {
    id = "prod_us_action-service-slack-verification-token"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  prod_us_action-service_rahul-app-token = {
    id = "prod_us_action-service-rahul-app-token"
    labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
}

/******************************************
  Serverless Neg configurations
*******************************************/
region   = "us-east4"
neg_name = "prod-us-action-service-us-east4-neg"

serverless_negs = {
  "action-service-us-east4" = {             # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["action-service"] # supply respective cloud run services
  },
}

# /******************************************
#   Load balancer components configs --
# *******************************************/

host_project_id         = "rahul-management"
address_name            = "prod-us-action-service-ext-lb-static-ip"
url_map_name            = "prod-us-action-service-ext-lb"
path_matcher_name       = "prod-us-action-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-action-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-action-service-ext-lb-forwarding-rule"

certificate_name = "prod-us-action-service-cert"

managed_certificates = {
  "prod-us-action-service-cert-pre-dns-cutover" = {
    domain_name              = "actions.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },

  "prod-us-action-service-cert" = {
    domain_name              = "actions.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "action-service"

backend_buckets = {}

backend_services = {
  "action-service" = {
    service_name = "prod-us-action-service-ext-lb-backend-service"
    neg_name     = "prod-us-action-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}
