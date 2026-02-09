service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Artifact Registry (dev-specific)
*******************************************/

repo = {
  dev-us-east4-status-board-service-gar = {
    repo_name   = "dev-us-east4-status-board-service-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "status-board-service",
      region      = "us-east4"
    }
  }
}

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  status-board-service = {
    service_account_name = "status-board-service"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_status-board-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_status-board-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "status-board-service" = {
    service_name                  = "dev-status-board-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "status-board-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "status-board-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "status-board-service"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }

    volumes = [
      {
        name = "staging_aws_status-board-service"
        secret = {
          secret = "staging_aws_status-board-service"
          items = {
            path    = "staging_aws_status-board-service.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_status-board-service"
        secret = {
          secret = "staging_status-board-service"
          items = {
            path    = "staging_status-board-service.json"
            version = "11"
          }
        }
      }
    ]

    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-status-board-service-gar/status-board-service:master-bdbc314-20250821T160849Z"
        container_name  = "status-board-service"
        ports = {
          container_port = 8081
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
            name       = "staging_aws_status-board-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_status-board-service"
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
            port         = 8081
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
            port         = 8081
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "dev-status-board-service-us-east4-neg"

serverless_negs = {
  "dev-status-board-service-us-east4-neg" = {
    cloud_run_services = ["dev-status-board-service-us-east4-cr"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "dev-status-board-service-cert"
managed_certificates = {
  "dev-status-board-service-cert" = {
    domain_name              = "boards-service.rahuldev.co"
    description              = "Dev certificate for status-board-service"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "dev-status-board-service-ext-lb-static-ip"
url_map_name            = "dev-status-board-service-ext-lb"
path_matcher_name       = "dev-status-board-service-ext-lb-path-matcher"
target_https_proxy_name = "dev-status-board-service-ext-lb-https-proxy"
forwarding_rule_name    = "dev-status-board-service-ext-lb-forwarding-rule"

default_service_key = "status-board-service"

backend_buckets = {}

backend_services = {
  "status-board-service" = {
    service_name = "dev-status-board-service-ext-lb-backend-service"
    neg_name     = "dev-status-board-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "dev-status-board-service-int-lb"

network_self_link = "projects/rahul-management/global/networks/dev-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "dev"
}

int_managed_certificates = {
  "dev-status-board-int-cert" = {
    domain_name              = "boards-internal-service.rahuldev.co"
    description              = "Certificate for the status-board-service internal domain (dev)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

int_default_service_key = "dev-status-board-service-us-east4"

backends = {
  "dev-status-board-service-us-east4" = {
    serverless_neg_name = "dev-status-board-service-us-east4-neg"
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
