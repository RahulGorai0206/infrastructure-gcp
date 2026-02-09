host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  federation-custom-resource-internal-rest = {
    repo_name   = "dev-us-east4-federation-custom-resource-internal-rest-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-custom-resource-internal-rest",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  federation-custom-resource-internal-rest = {
    service_account_name = "fed-custom-res-internal-rest"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-staging-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource-internet-rest" = {
    service_name                  = "dev-fed-custom-resource-internal-rest-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-custom-resource-internal-rest"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-custom-res-internal-rest@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "federation-custom-resource-internet-rest"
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
        name = "staging_aws_federation-custom-resource"
        secret = {
          secret = "staging_aws_federation-custom-resource"
          items = {
            path    = "staging_aws_federation-custom-resource.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-custom-resource"
        secret = {
          secret = "staging_federation-custom-resource"
          items = {
            path    = "staging_federation-custom-resource.json"
            version = "22"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:staging-internal-rest"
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
            name       = "staging_aws_federation-custom-resource"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-custom-resource"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-federation-custom-resource-internal-rest-us-east4-neg"

serverless_negs = {
  "dev-federation-custom-resource-internal-rest-us-east4-neg" = {
    cloud_run_services = ["dev-federation-custom-resource-internal-rest-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-federation-custom-resource-internal-rest-us-east4-int-cert" = {
    domain_name = "crc-internal.rahuldev.co"
    description = "Certificate for the federation-custom-resource-internal-rest internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-fed-custom-resource-int-rest-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-federation-custom-resource-internal-rest-us-east4" = {
    serverless_neg_name = "dev-federation-custom-resource-internal-rest-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["crc-internal.rahuldev.co"]
    path_matcher = "dev-federation-custom-resource-internal-rest-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-federation-custom-resource-internal-rest-us-east4"
      },

    ]
  },
]
labels = {
  environment = "dev"
}
