host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rahul-production-us"



service_account_configs = {
  federation-custom-resource-internal-rest = {
    service_account_name = "fed-custom-res-internal-rest"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-production-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource-internet-rest" = {
    service_name                  = "prod-us-fed-cr-int-rest-ue4-cr"
    datadog_service_name          = "federation-custom-resource-internal-rest"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-custom-res-internal-rest@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "federation-custom-resource-internet-rest"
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
        name = "prod_aws_federation-custom-resource"
        secret = {
          secret = "prod_aws_federation-custom-resource"
          items = {
            path    = "prod_aws_federation-custom-resource.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-custom-resource"
        secret = {
          secret = "prod_us_federation-custom-resource"
          items = {
            path    = "prod_us_federation-custom-resource.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production-internal-rest"
        container_name  = "federation-custom-resource-internet-rest"
        ports = {
          container_port = 9747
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
            name       = "prod_aws_federation-custom-resource"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-custom-resource"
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

region   = "us-east4"
neg_name = "prod-us-fed-cr-int-rest-ue4-neg"

serverless_negs = {
  "prod-us-fed-cr-int-rest-ue4-neg" = {
    cloud_run_services = ["prod-us-fed-cr-int-rest-ue4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
managed_certificates = {
  "prod-us-fed-cr-internal-rest-ue4-int-cert" = {
    domain_name              = "crc-internal.prod-us.rahuldev.co"
    description              = "Certificate for the federation-custom-resource-internal-rest internal domain"
    create_dns_record        = true
    create_validation_record = true
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------


backends = {
  "prod-us-fed-cr-int-rest-ue4" = {
    serverless_neg_name = "prod-us-fed-cr-int-rest-ue4-neg"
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
default_service_key = "prod-us-fed-cr-int-rest-ue4"

int_lb_name = "prod-us-fed-cr-int-rest-us-east4-ilb"
