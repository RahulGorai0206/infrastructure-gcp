
/******************************************
  Details of hcm-hub-web Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-hcm-hub-web-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "hcm-hub-web",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  hcm-hub-web = {
    service_account_name = "hcm-hub-web"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_hcm-hub-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_hcm-hub-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "hcm-hub-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "hcm-hub-staging"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "hcm-hub-web" = {
    service_name                  = "dev-hcm-hub-web-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "hcm-hub-web"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "hcm-hub-web@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "hcm-hub-web"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_hcm-hub-web"
        secret = {
          secret = "staging_aws_hcm-hub-web"
          items = {
            path    = "staging_aws_hcm-hub-web.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_hcm-hub-web"
        secret = {
          secret = "staging_hcm-hub-web"
          items = {
            path    = "staging_hcm-hub-web.json"
            version = "13"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-hcm-hub-web-gar/hcm-hub-web:1.0.0"
        container_name  = "hcm-hub-web"
        ports = {
          container_port = 4000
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
            name       = "staging_aws_hcm-hub-web"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_hcm-hub-web"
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
            port         = 4000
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
            port         = 4000
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 0
      max_instance_count = 4
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-hcm-hub-web-us-east4-neg"

serverless_negs = {
  "hcm-hub-web-us-east4-neg" = {                         # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-hcm-hub-web-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-hcm-hub-web-cert"
domain_names = [
  "hcm-hub.rahuldev.co",
]
location = "global"

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------
int_certificate_name = "dev-us-east4-hcm-hub-web-int-cert"
int_domain_names = [
  "hcm-hub-internal.rahuldev.co",
]

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-us-east4-hcm-hub-web-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-us-east4-hcm-hub-web" = {
    serverless_neg_name = "dev-hcm-hub-web-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["hcm-hub-internal.rahuldev.co"]
    path_matcher = "dev-us-east4-hcm-hub-web-pm"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-us-east4-hcm-hub-web"
      },
      # {
      #   paths = ["", ""]
      #   redirect = {
      #     path_redirect = ""
      #   }
      # }
    ]
  },
  # {
  #   hosts        = [""]
  #   path_matcher = ""
  #   paths = [
  #     {
  #       paths   = ["/*"]
  #       backend = ""
  #     }
  #   ]
  # }
]
labels = {
  environment = "dev"
}
# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "hcm-hub-web"
# domain               = "hcm-hub.rahuldev.co"
# certificate_map_name = "dev-hcm-hub-web-cert-map"
# backend_config = {
#   neg_name = "dev-hcm-hub-web-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["hcm-hub.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

prefix               = "dev"
name                 = "hcm-hub-web"
certificate_map_name = "dev-hcm-hub-web-cert-map"
backend_services = {
  "hcm-hub-web" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-hcm-hub-web-us-east4-neg"
  },
}
default_backend_key = "hcm-hub-web"
routing_rules = [
  {
    hostnames           = ["hcm-hub.rahuldev.co"]
    default_backend_key = "hcm-hub-web"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "hcm-hub-staging" = {
    topic_name = "hcm-hub-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "hcm-hub-staging"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "hcm-hub-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "hcm-hub-staging-dlq" = {
    topic_name = "hcm-hub-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "hcm-hub-staging-dlq-subscription"
      }
    ]
  }
}
