
/******************************************
  Details of hcm-hub-web Artifact Repository
 *****************************************/

service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


service_account_configs = {
  hcm-hub-web = {
    service_account_name = "hcm-hub-web"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_hcm-hub-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_hcm-hub-web",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "hcm-hub-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "hcm-hub-production"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "hcm-hub-web" = {
    service_name                  = "prod-us-hcm-hub-web-us-east4-cr"
    datadog_service_name          = "hcm-hub-web"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "hcm-hub-web@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "hcm-hub-web"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "PRIVATE_RANGES_ONLY"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_hcm-hub-web"
        secret = {
          secret = "prod_aws_hcm-hub-web"
          items = {
            path    = "prod_aws_hcm-hub-web.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_hcm-hub-web"
        secret = {
          secret = "prod_us_hcm-hub-web"
          items = {
            path    = "prod_us_hcm-hub-web.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-hcm-hub-web-gar/hcm-hub-web:production"
        container_name  = "hcm-hub-web"
        ports = {
          container_port = 4000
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
            name       = "prod_aws_hcm-hub-web"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_hcm-hub-web"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 4
    }
  }
}
# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "prod-us-hcm-hub-web-us-east4-neg"

serverless_negs = {
  "prod-us-hcm-hub-web-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["prod-us-hcm-hub-web-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "prod-us-hcm-hub-web-cert"
domain_names = [
  "hcm-hub.prod-us.rahuldev.co",
]
location = "global"

# ----------------------------------------------------
# Google regional-int-certs ---
# ----------------------------------------------------

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------


backends = {
  "prod-us-us-east4-hcm-hub-web-int-lb" = {
    serverless_neg_name = "prod-us-hcm-hub-web-us-east4-neg"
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
# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "prod-us"
# name                 = "hcm-hub-web"
# domain               = "hcm-hub.prod-us.rahuldev.co"
# certificate_map_name = "prod-us-hcm-hub-web-cert-map"
# backend_config = {
#   neg_name = "prod-us-hcm-hub-web-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["hcm-hub.prod-us.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]

prefix               = "prod-us"
ext_lb_name          = "hcm-hub-web"
int_lb_name          = "prod-us-us-east4-hcm-hub-web-int-lb"
certificate_map_name = "prod-us-hcm-hub-web-cert-map"
backend_services = {
  "hcm-hub-web" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "prod-us-hcm-hub-web-us-east4-neg"
  },
}
default_backend_key = "hcm-hub-web"
routing_rules = [
  {
    hostnames           = ["hcm-hub.prod-us.rahuldev.co"]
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
  "hcm-hub-production" = {
    topic_name = "hcm-hub-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "hcm-hub-production"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "hcm-hub-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "hcm-hub-production-dlq" = {
    topic_name = "hcm-hub-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "hcm-hub-production-dlq-subscription"
      }
    ]
  }
}
network_self_link    = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link     = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
default_service_key  = "prod-us-us-east4-hcm-hub-web-int-lb"
managed_certificates = { "prod-us-us-east4-hcm-hub-web-int-cert" = { domain_name = "hcm-hub-internal.prod-us.rahuldev.co", description = "Internal Cert", create_dns_record = true, create_validation_record = true } }
