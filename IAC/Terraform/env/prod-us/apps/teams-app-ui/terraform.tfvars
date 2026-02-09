service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  teams-app-ui = {
    service_account_name = "teams-app-ui-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_teams-app-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_teams-app-ui",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}



cloud_run = {
  "teams-app-ui" = {
    service_name                  = "teams-app-ui"
    datadog_service_name          = "teams-app-ui"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "teams-app-ui-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "teams-app-ui"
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
        name = "prod_aws_teams-app-ui"
        secret = { secret = "prod_aws_teams-app-ui",
        items = { path = "prod_aws_teams-app-ui.json", version = "latest" } }
      },
      {
        name = "prod_us_teams-app-ui"
        secret = { secret = "prod_us_teams-app-ui",
        items = { path = "prod_us_teams-app-ui.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_name  = "teams-app-ui"
        container_image = "us-east4-docker.pkg.dev/rbn-development/teams-app-ui/teams-app-ui:production"
        ports = {
          container_port = 8080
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
          { name       = "prod_aws_teams-app-ui",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "prod_us_teams-app-ui",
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
            port         = 8080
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
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-teams-app-ui-us-east4-neg"

serverless_negs = {
  "prod-us-teams-app-ui-us-east4-neg" = {
    cloud_run_services = ["teams-app-ui"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/
certificate_name = "prod-us-teams-app-cert"

managed_certificates = {
  "prod-us-teams-app-ui-cert-pre-dns-cutover" = {
    domain_name              = "teams-app-ui.prod-us.rahuldev.co"
    description              = "Pre-cutover certificate for Teams App UI"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },


  "prod-us-teams-app-ui-cert" = {
    domain_name              = "teams-app-ui.rahul.com"
    description              = "Production certificate for teams-app-ui"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  },

}

address_name            = "prod-us-teams-app-ui-ext-lb-static-ip"
url_map_name            = "prod-us-teams-app-ui-ext-lb"
path_matcher_name       = "prod-us-teams-app-ui-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-teams-app-ui-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-teams-app-ui-ext-lb-forwarding-rule"

# -----------------------------------------------------------------
# Backend Configuration
# -----------------------------------------------------------------
default_service_key = "teams-app-ui"
backend_buckets     = {}
backend_services = {
  "teams-app-ui" = {
    service_name = "prod-us-teams-app-ui-backend-service"
    neg_name     = "prod-us-teams-app-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      {
        priority = 10,
        paths = [
          "/ui",
          "/ui/{path=**}",
          "/bot",
          "/bot/{path=**}"
        ]
      }
    ]
  }
}
