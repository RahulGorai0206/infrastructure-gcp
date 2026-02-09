/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

region = "us-east4"


service_account_configs = {
  federation-insights = {
    service_account_name = "federation-insights"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-insights",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-insights",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-insights" = {
    service_name                  = "prod-us-federation-insights-us-east4-cr"
    datadog_service_name          = "federation-insights"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-insights@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-insights"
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
        name = "prod_aws_federation-insights"
        secret = {
          secret = "prod_aws_federation-insights"
          items = {
            path    = "prod_aws_federation-insights.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-insights"
        secret = {
          secret = "prod_us_federation-insights"
          items = {
            path    = "prod_us_federation-insights.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-insights-gar/federation-insights:production"
        container_name  = "federation-insights"
        ports = {
          container_port = 9747
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }


        resources = {
          startup_cpu_boost = true
          cpu_idle          = false
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }


        volume_mounts = [
          {
            name       = "prod_aws_federation-insights"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-insights"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 9747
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
            port         = 9747
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------
neg_name = "prod-us-federation-insights-us-east4-neg"

serverless_negs = {
  "prod-us-federation-insights-us-east4-neg" = {
    cloud_run_services = ["prod-us-federation-insights-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
managed_certificates = {
  "prod-us-federation-insights-us-east4-int-cert" = {
    domain_name              = "insights.prod-us.rahuldev.co"
    description              = "Certificate for the federation-insights internal domain"
    create_dns_record        = true
    create_validation_record = true
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------


backends = {
  "prod-us-federation-insights-us-east4-int-lb" = {
    serverless_neg_name = "prod-us-federation-insights-us-east4-neg"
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
  },
}


labels = {
  environment = "prod-us"
}
network_self_link   = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link    = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
default_service_key = "prod-us-federation-insights-us-east4-int-lb"

int_lb_name = "prod-us-federation-insights-us-east4-int-lb"
