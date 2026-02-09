service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  support-slack = {
    service_account_name = "support-slack-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_support-slack",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_support-slack",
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
  "support-slack" = {
    service_name                  = "support-slack"
    datadog_service_name          = "support-slack"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "support-slack-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "support-slack"
    }
    volumes = [
      {
        name = "prod_aws_support-slack"
        secret = {
          secret = "prod_aws_support-slack"
          items = {
            path    = "prod_aws_support-slack.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_support-slack"
        secret = {
          secret = "prod_us_support-slack"
          items = {
            path    = "prod_us_support-slack.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-support-slack-gar/rahul-support-slack:production"
        container_name  = "support-slack"
        ports = {
          container_port = 8430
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
            name       = "prod_aws_support-slack"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_support-slack"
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
            port         = 8430
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 60
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8430
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-support-slack-us-east4-neg"

serverless_negs = {
  "prod-us-support-slack-us-east4-neg" = {
    cloud_run_services = ["support-slack"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-support-slack-cert"
managed_certificates = {
  "prod-us-support-slack-cert-pre-dns-cutover" = {
    domain_name              = "support-slack.services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-support-slack-cert" = {
    domain_name              = "support-slack.services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "prod-us-support-slack-ext-lb-static-ip"
url_map_name            = "prod-us-support-slack-ext-lb"
path_matcher_name       = "prod-us-support-slack-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-support-slack-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-support-slack-ext-lb-forwarding-rule"

default_service_key = "support-slack"

backend_buckets = {}

backend_services = {
  "support-slack" = {
    service_name = "prod-us-support-slack-ext-lb-backend-service"
    neg_name     = "prod-us-support-slack-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/******************************************
  Internal Load Balancer Configuration
*******************************************/


int_managed_certificates = {
  "prod-us-support-slack-internal-us-east4-int-cert" = {
    domain_name              = "support-slack-internal.prod-us.rahuldev.co"
    description              = "Certificate for the support-slack internal domain"
    create_dns_record        = true
    create_validation_record = true
  },
}

backends = {
  "prod-us-support-slack-us-east4-int-lb" = {
    serverless_neg_name = "prod-us-support-slack-us-east4-neg"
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
network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

int_lb_name = "prod-us-support-slack-us-east4-int-lb"

int_default_service_key = "prod-us-support-slack-us-east4-int-lb"
