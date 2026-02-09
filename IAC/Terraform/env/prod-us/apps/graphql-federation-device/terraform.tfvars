host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  graphql-federation-device = {
    service_account_name = "graphql-federation-device-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_graphql-federation-device",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_graphql-federation-device",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "graphql-federation-device" = {
    service_name                  = "graphql-federation-device"
    datadog_service_name          = "graphql-federation-device"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-federation-device-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "graphql-federation-device"
    }
    volumes = [
      {
        name = "prod_aws_graphql-federation-device"
        secret = {
          secret = "prod_aws_graphql-federation-device"
          items = {
            path    = "prod_aws_graphql-federation-device.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_graphql-federation-device"
        secret = {
          secret = "prod_us_graphql-federation-device"
          items = {
            path    = "prod_us_graphql-federation-device.json"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-device-gar/rahul-graphql-device:production"
        container_name  = "graphql-federation-device"
        ports = {
          container_port = 9733
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_graphql-federation-device"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_graphql-federation-device"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
        ]
        resources = {
          cpu_idle          = false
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
            port         = 9733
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
            port         = 9733
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

neg_name = "prod-us-graphql-federation-device-us-east4-neg"

serverless_negs = {
  "prod-us-graphql-federation-device-us-east4-neg" = {
    cloud_run_services = ["graphql-federation-device"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name       = "prod-us-graphql-federation-device-lb"
region            = "us-east4"
network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-graphql-federation-device-pre-cutover-int-cert" = {
    domain_name              = "device.prod-us.rahuldev.co"
    description              = "Certificate for the graphql-federation-device internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-graphql-federation-device-cert" = {
    domain_name              = "device.rahul.com"
    description              = "Certificate for the graphql-federation-device internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-graphql-federation-device-us-east4"

backends = {
  "prod-us-graphql-federation-device-us-east4" = {
    serverless_neg_name = "prod-us-graphql-federation-device-us-east4-neg"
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
