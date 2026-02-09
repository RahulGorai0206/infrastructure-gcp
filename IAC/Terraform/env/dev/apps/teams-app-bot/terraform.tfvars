service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  dev-us-east4-teams-app-bot-gar = {
    repo_name   = "dev-us-east4-teams-app-bot-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "teams-app-bot",
      region      = "us-east4"
    }
  }
}


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "rahul-notifications-bot-staging" = {
    topic_name = "rahul-notifications-bot-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-notifications-bot-to-teams-app-bot-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-notifications-bot-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "rahul-notifications-bot-staging-dlq" = {
    topic_name = "rahul-notifications-bot-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "rahul-notifications-bot-staging-dlq-subscription"
      }
    ]
  },
  "visit-events-staging" = {
    topic_name   = "visit-events-staging"
    create_topic = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "visit-to-teams-app-bot-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "visit-events-staging-dlq" = {
    topic_name   = "visit-events-staging-dlq"
    create_topic = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "visit-events-staging-dlq-subscription"
      }
    ]
  }
}

service_account_configs = {
  teams-app-bot = {
    service_account_name = "teams-app-bot"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "rahul-notifications-bot-to-teams-app-bot-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "visit-to-teams-app-bot-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_teams-app-bot",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_teams-app-bot",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "teams-app-bot" = {
    service_name                  = "dev-teams-app-bot-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "teams-app-bot"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "teams-app-bot@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "teams-app-bot"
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
        name = "staging_aws_teams-app-bot"
        secret = {
          secret = "staging_aws_teams-app-bot"
          items = {
            path    = "staging_aws_teams-app-bot.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_teams-app-bot"
        secret = {
          secret = "staging_teams-app-bot"
          items = {
            path    = "staging_teams-app-bot.json"
            version = "17"
          }
        }
      }
    ]
    containers = [
      {
        container_name  = "teams-app-bot"
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-teams-app-bot-gar/teams-app-bot:dev"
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
          {
            name       = "staging_aws_teams-app-bot"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_teams-app-bot"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        liveness_probe = {
          initial_delay_seconds = 20
          timeout_seconds       = 20
          period_seconds        = 20
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8080
            http_headers = []
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 8080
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
neg_name = "dev-teams-app-bot-us-east4-neg"

serverless_negs = {
  "dev-teams-app-bot-us-east4-neg" = {
    cloud_run_services = ["dev-teams-app-bot-us-east4-cr"]
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id = "rahul-management"

location = "global"
managed_certificates = {
  "dev-teams-app-bot-cert" = {
    domain_name = "teams-app-bot.rahuldev.co"
    description = "Certificate for the teams-app-bot"
  },
}

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "teams-app-bot"
certificate_map_name = "dev-teams-app-bot-cert-map"
backend_services = {
  "teams-app-bot" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-teams-app-bot-us-east4-neg"
  },
}
default_backend_key = "teams-app-bot"
routing_rules = [
  {
    hostnames           = ["teams-app-bot.rahuldev.co"]
    default_backend_key = "teams-app-bot"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "teams-app-bot"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificates = {
  "dev-teams-app-bot-us-east4-int-cert" = {
    domain_name = "teams-app-bot-internal.rahuldev.co"
    description = "Certificate for the teams-app-bot internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-teams-app-bot-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-teams-app-bot-us-east4" = {
    serverless_neg_name = "dev-teams-app-bot-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["teams-app-bot-internal.rahuldev.co"]
    path_matcher = "dev-teams-app-bot-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-teams-app-bot-us-east4"
      },
    ]
  },
]
labels = {
  environment = "dev"
}
