host_project_id                  = "rahul-management"
region                           = "us-east4"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# certificate_name = "dev-federation-custom-resource-query-builder-int-cert"
# domain_names     = ["crc.rahuldev.co"]

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-custom-resource-query-builder-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-custom-resource-query-builder",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------
pubsub_config = {
  "custom-resource-staging-event-bus" = {
    service_project_id = "rbn-development"
    topic_name         = "custom-resource-staging-event-bus"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }

    pull_subscriptions = [
      {
        name                         = "custom-resource-staging-internal-event-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-staging-internal-event-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
      {
        name                         = "custom-resource-staging-policy-event-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-staging-policy-event-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
      # {
      #   name                         = "custom-resource-staging-platform-event-queue"
      #   ack_deadline_seconds         = 10
      #   enable_exactly_once_delivery = true
      #   dead_letter_topic            = "custom-resource-staging-platform-event-dlq"
      #   maximum_backoff              = "600s"
      #   minimum_backoff              = "10s"
      # }
    ]
  },
  "custom-resource-staging-internal-event-dlq" = {
    topic_name = "custom-resource-staging-internal-event-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-staging-internal-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "custom-resource-staging-policy-event-dlq" = {
    topic_name = "custom-resource-staging-policy-event-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-staging-policy-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "custom-resource-staging-platform-event-dlq" = {
    topic_name = "custom-resource-staging-platform-event-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-staging-platform-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}


service_account_configs = {
  federation-custom-resource-query-builder = {
    service_account_name = "fed-cust-resource-query-build"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "custom-resource-staging-internal-event-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-custom-resource-query-builder",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-custom-resource-query-builder",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource-query-builder" = {
    service_name                  = "dev-fed-cust-resource-query-build-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-custom-resource-query-builder"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-cust-resource-query-build@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "federation-custom-resource-query-builder"
    }
    volumes = [
      {
        name = "staging_aws_federation-custom-resource-query-builder"
        secret = {
          secret = "staging_aws_federation-custom-resource-query-builder"
          items = {
            path    = "staging_aws_federation-custom-resource-query-builder.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-custom-resource-query-builder"
        secret = {
          secret = "staging_federation-custom-resource-query-builder"
          items = {
            path    = "staging_federation-custom-resource-query-builder.json"
            version = "15"
          }
        }
      }
    ]
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:staging-query-builder"
        container_name  = "federation-custom-resource-query-builder"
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
            name       = "staging_aws_federation-custom-resource-query-builder"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-custom-resource-query-builder"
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
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------
neg-name = "dev-federation-custom-resource-query-builder-us-east4-neg"

serverless_negs = {
  "dev-federation-custom-resource-query-builder-us-east4-neg" = {
    cloud_run_services = ["dev-federation-custom-resource-query-builder-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-federation-custom-resource-query-builder-us-east4-int-cert" = {
    domain_name = "crc.rahuldev.co"
    description = "Certificate for the federation-custom-resource-query-builder internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-fed-cust-resource-query-build-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-federation-custom-resource-query-builder-us-east4" = {
    serverless_neg_name = "dev-federation-custom-resource-query-builder-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["crc.rahuldev.co"]
    path_matcher = "dev-federation-custom-resource-query-builder-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-federation-custom-resource-query-builder-us-east4"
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
