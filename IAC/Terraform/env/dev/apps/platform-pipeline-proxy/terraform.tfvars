service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "platform-pipeline-proxy"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "platform-pipeline-proxy",
      region      = "us-east4"
    }
  }
}


service_account_configs = {
  platform-pipeline-proxy = {
    service_account_name = "platform-pipeline-proxy"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_platform-pipeline-proxy",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_platform-pipeline-proxy",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "staging-event-pipeline-topic"
      role       = "roles/pubsub.publisher"
    }
  }
}

cloud_run = {
  "platform-pipeline-proxy" = {
    service_name                  = "dev-platform-pipeline-proxy-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "platform-pipeline-proxy"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "platform-pipeline-proxy@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "platform-pipeline-proxy"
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
        name = "staging_aws_platform-pipeline-proxy"
        secret = {
          secret = "staging_aws_platform-pipeline-proxy"
          items = {
            path    = "staging_aws_platform-pipeline-proxy.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_platform-pipeline-proxy"
        secret = {
          secret = "staging_platform-pipeline-proxy"
          items = {
            path    = "staging_platform-pipeline-proxy.json"
            version = "9"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/platform-pipeline-proxy/master-7345da1-20250930T143651Z"
        container_name  = "platform-pipeline-proxy"
        ports = {
          container_port = 54322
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
            name       = "staging_aws_platform-pipeline-proxy"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_platform-pipeline-proxy"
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
            port         = 54322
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
            port         = 54322
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-platform-pipeline-proxy-us-east4-neg"

serverless_negs = {
  "dev-platform-pipeline-proxy-us-east4-neg" = {
    cloud_run_services = ["dev-platform-pipeline-proxy-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-platform-pipeline-proxy-us-east4-int-cert" = {
    domain_name = "pipeline-proxy.rahuldev.co"
    description = "Certificate for the platform-pipeline-proxy internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-platform-pipeline-proxy-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-platform-pipeline-proxy-us-east4" = {
    serverless_neg_name = "dev-platform-pipeline-proxy-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["pipeline-proxy.rahuldev.co"]
    path_matcher = "dev-platform-pipeline-proxy-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-platform-pipeline-proxy-us-east4"
      },
      # {
      #   paths = ["", ""]
      #   redirect = {
      #     path_redirect = ""
      #   }
      # }
    ]
  },
]
labels = {
  environment = "dev"
}

pubsub_config = {
  "staging-event-pipeline-topic" = {
    service_project_id = "rbn-development"
    topic_name         = "staging-event-pipeline-topic"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "staging-event-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = false
      },
    ]
  }
}
