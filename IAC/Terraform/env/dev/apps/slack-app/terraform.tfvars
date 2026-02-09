/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-slack-app-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "slack-app",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "rahul-notifications-bot-staging" = {
    topic_name   = "rahul-notifications-bot-staging"
    create_topic = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "rahul-notifications-bot-to-slack-app-bot-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "rahul-notifications-bot-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "slack-app@rbn-development.iam.gserviceaccount.com"
      }
    ]
  },
  "rahul-notifications-bot-staging-dlq" = {
    topic_name   = "rahul-notifications-bot-staging-dlq"
    create_topic = false
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "rahul-notifications-bot-staging-dlq-subscription"
        service_account = "slack-app@rbn-development.iam.gserviceaccount.com"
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
        name                         = "visit-to-slack-app-bot-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "visit-events-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "slack-app@rbn-development.iam.gserviceaccount.com"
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
        name            = "visit-events-staging-dlq-subscription"
        service_account = "slack-app@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
}

service_account_configs = {
  slack-app = {
    service_account_name = "slack-app"
    # custom_role_id          = "slack_app_role"
    # custom_role_permissions = ["storage.objects.get", "storage.objects.list"]
    # project_level_roles     = ["roles/secretmanager.secretAccessor", "roles/storage.objectUser", "projects/rbn-development/roles/slack_app_role", "roles/pubsub.viewer", "roles/pubsub.subscriber"]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_slack-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_slack-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  subscription_bindings = {
    "pubsub-subscriber-1" = {
      subscription_name = "rahul-notifications-bot-to-slack-app-bot-staging-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "pubsub-subscriber-2" = {
      subscription_name = "visit-to-slack-app-bot-staging-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "slack-app" = {
    service_name                  = "dev-slack-app-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "slack-app"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "slack-app@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "slack-app"
    }
    vpc_access = { # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_slack-app"
        secret = {
          secret = "staging_aws_slack-app"
          items = {
            path    = "staging_aws_slack-app.json"
            version = "3"
          }
        }
      },
      {
        name = "staging_slack-app"
        secret = {
          secret = "staging_slack-app"
          items = {
            path    = "staging_slack-app.json"
            version = "15"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-slack-app-gar/slack-app:1.0.2"
        container_name  = "slack-app"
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
            name       = "staging_aws_slack-app"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_slack-app"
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
            port         = 8080
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 5
          timeout_seconds       = 10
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
neg_name = "dev-slack-app-us-east4-neg"

serverless_negs = {
  "dev-slack-app-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-slack-app-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-slack-app-cert"
domain_names = [
  "slack-app-bot.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "slack-app"
# domain               = "slack-app-bot.rahuldev.co"
# certificate_map_name = "dev-slack-app-cert-map"
# backend_config = {
#   neg_name = "dev-slack-app-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["slack-app-bot.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "slack-app"
certificate_map_name = "dev-slack-app-cert-map"
backend_services = {
  "slack-app" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-slack-app-us-east4-neg"
  },
}
default_backend_key = "slack-app"
routing_rules = [
  {
    hostnames           = ["slack-app-bot.rahuldev.co"]
    default_backend_key = "slack-app"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
