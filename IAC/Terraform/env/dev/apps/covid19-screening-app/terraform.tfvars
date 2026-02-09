service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-covid19-screening-app-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "covid19-screening-app",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  covid19-screening-app = {
    service_account_name = "covid19-screening-app"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "staging-covid-19-screening-app-seat-reservations-dlq"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "health-checkpoints-staging"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "scheduler-staging-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    },
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "staging-covid-19-screening-app-seat-reservations-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "staging-covid-19-screening-app-seat-reservations-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}



cloud_run = {
  "covid19-screening-app" = {
    service_name                  = "dev-covid19-screening-app-us-east4-cr"
    datadog_service_name          = "covid19-screening-app"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "covid19-screening-app@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "covid19-screening-app"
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
        name = "staging_aws_covid19-screening-app"
        secret = {
          secret = "staging_aws_covid19-screening-app",
          items = {
            path    = "staging_aws_covid19-screening-app.json",
            version = "2"
          }
        }
      },
      {
        name = "staging_covid19-screening-app"
        secret = {
          secret = "staging_covid19-screening-app",
          items = {
            path    = "staging_covid19-screening-app.json",
            version = "21"
          }
        }
      },
      {
        name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron"
        secret = {
          secret = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
          items = {
            path    = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron.json",
            version = "4"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:v3"

        container_name = "covid19-screening-app"
        ports = {
          container_port = 3000
          name           = "http1"
        }
        container_command = []
        container_args    = ["npm", "run", "start:app"]
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          { name       = "staging_aws_covid19-screening-app",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "staging_covid19-screening-app",
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          { name       = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]


        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 3000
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
            port         = 3000
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  # "staging-covid-19-screening-app-seat-reservations" = {
  #   service_project_id = "rbn-development"
  #   topic_name         = "staging-covid-19-screening-app-seat-reservations"
  #   topic_labels = {
  #     env    = "dev"
  #     region = "us-east4"
  #   }

  #   pull_subscriptions = [
  #     {
  #       name                         = "staging-covid-19-screening-app-seat-reservations-subscription"
  #       ack_deadline_seconds         = 10
  #       enable_exactly_once_delivery = true
  #       dead_letter_topic            = "staging-covid-19-screening-app-seat-reservations-dlq"
  #       maximum_backoff              = "600s"
  #       minimum_backoff              = "10s"
  #     },
  #   ]
  # },
  "staging-covid-19-screening-app-seat-reservations-dlq" = {
    topic_name = "staging-covid-19-screening-app-seat-reservations-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "staging-covid-19-screening-app-seat-reservations-dlq-subscription"
      }
    ]
  },
  "health-checkpoints-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "health-checkpoints-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}


# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-covid19-screening-app-us-east4" = {
    name                          = "dev-covid19-screening-app-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "covid19-screening-app"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:dev"
    argument                      = ["npm", "run", "start:batch"]
    cloud_run_deletion_protection = true
    container_command             = []
    volumes = [
      {
        name = "staging_aws_covid19-screening-app"
        secret = {
          secret_name = "staging_aws_covid19-screening-app"
          items = [
            {
              path    = "staging_aws_covid19-screening-app.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "staging_covid19-screening-app"
        secret = {
          secret_name = "staging_covid19-screening-app"
          items = [
            {
              path    = "staging_covid19-screening-app.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron"
        secret = {
          secret_name = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron"
          items = [
            {
              path    = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_covid19-screening-app",
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_covid19-screening-app",
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_covid19-screening-app_cron_health-checkpoint-batch-cron",
        mount_path = "/etc/env-secrets.d/30_secrets"
      }
    ]
    exec = true
    labels = {
      environment = "dev",
      purpose     = "covid19-screening-app",
      region      = "us-east4"
    }
    launch_stage = "GA"
    cpu_idle     = true
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "covid19-screening-app@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"

    vpc_direct_egress = [{
      network    = "projects/rahul-management/global/networks/dev-main-vpc"
      subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      tags       = []
    }]
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}


# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-us-east4-covid19-screening-app" = {
    name                  = "dev-covid19-screening-app-us-east4-scheduler-job"
    region                = "us-east4"
    target_service_name   = "dev-covid19-screening-app-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/45 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-covid19-screening-app-us-east4-neg"

serverless_negs = {
  "dev-covid19-screening-app-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-covid19-screening-app-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-covid19-screening-app-cert"
domain_names = [
  "covid19-screening.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

prefix               = "dev"
name                 = "covid19-screening-app"
certificate_map_name = "dev-covid19-screening-app-cert-map"
backend_services = {
  "covid19-screening-app" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-covid19-screening-app-us-east4-neg"
  },
}
default_backend_key = "covid19-screening-app"
routing_rules = [
  {
    hostnames           = ["covid19-screening.rahuldev.co"]
    default_backend_key = "covid19-screening-app"
    path_rules = [
      # {
      #   paths       = [""]
      #   backend_key = "covid19-screening-app"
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
  "dev-covid19-screening-app-us-east4-int-cert" = {
    domain_name = "covid19-screening-internal.rahuldev.co"
    description = "Certificate for the covid19-screening-app internal domain"
  },
}

# ----------------------------------------------------
# Regional Internal Load Balancer configurations ---
# ----------------------------------------------------

int_lb_name = "dev-covid19-screening-app-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-covid19-screening-app-us-east4" = {
    serverless_neg_name = "dev-covid19-screening-app-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["covid19-screening-internal.rahuldev.co"]
    path_matcher = "dev-covid19-screening-app-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-covid19-screening-app-us-east4"
      },
    ]
  },
]
labels = {
  environment = "dev"
}
