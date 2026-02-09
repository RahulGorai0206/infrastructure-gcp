/******************************************
  Details of API Artifact Repository
 *****************************************/

service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-api-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "api",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  api = {
    service_account_name = "api-internal-php8"
  }
}

topic_iam_configs = ["rahul_sync_calendar_queue_topic_staging", "rahul_email_queue_staging", "desk-checkin-reminders-intake-staging", "rahul-notifications-bot-staging"]
# subscription_iam_configs = []
gcs_iam_configs = ["gcp-api-staging-bucket", "api-media-staging", "api-documents-staging"]


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_api-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_api-service_mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_api-proxysql-sidecar",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_api_config_certs_microsoft-staging__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "staging_api_config_certs_microsoft-staging__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_06" = {
    secret_name = "staging_api_config_certs_star__crt",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_07" = {
    secret_name = "staging_api_config_certs_custom-staging__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_08" = {
    secret_name = "staging_api_config_certs_custom-staging__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_09" = {
    secret_name = "staging_api_config_certs_okta-staging__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_10" = {
    secret_name = "staging_api_config_certs_okta-staging__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_11" = {
    secret_name = "staging_api_config_certs_onelogin-staging__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_12" = {
    secret_name = "staging_api_config_certs_onelogin-staging__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_13" = {
    secret_name = "staging_api_config_certs_rippling-staging__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_14" = {
    secret_name = "staging_api_config_certs_rippling-staging__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_15" = {
    secret_name = "staging_api_config_php-fpm__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_16" = {
    secret_name = "staging_api_config_www__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_17" = {
    secret_name = "staging_api_config_zz-docker__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_18" = {
    secret_name = "staging_api_config_php__ini",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_19" = {
    secret_name = "staging_api_config_dnsmasq__conf",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_20" = {
    secret_name = "staging_api-service",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_22" = {
    secret_name = "staging_aws_api-internal",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_23" = {
    secret_name = "staging_api-internal",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_21" = {
    secret_name = "staging_aws_staging_api-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  # "secret_iam_member_25" = {
  #   secret_name = "staging_api-service_mysql-rw",
  #   role        = "roles/secretmanager.secretAccessor"
  # },
  # "secret_iam_member_26" = {
  #   secret_name = "staging_api-proxysql-sidecar",
  #   role        = "roles/secretmanager.secretAccessor"
  # },
  "secret_iam_member_24" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


cloud_run = {
  "api" = {
    service_name                  = "dev-api-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "api"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "api-internal-php8@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "api"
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
        name = "staging_aws_api-service"
        secret = { secret = "staging_aws_api-service",

        items = { path = "staging_aws_api-service.json", version = "10" } }
      },
      {
        name = "staging_api-service_mysql-rw"
        secret = { secret = "staging_api-service_mysql-rw",

        items = { path = "staging_api-service_mysql-rw.json", version = "26" } }
      },
      {
        name = "staging_api-proxysql-sidecar"
        secret = { secret = "staging_api-proxysql-sidecar",

        items = { path = "staging_api-proxysql-sidecar.json", version = "25" } }
      },
      {
        name = "staging_api_config_certs_microsoft-staging__cer"
        secret = { secret = "staging_api_config_certs_microsoft-staging__cer",

        items = { path = "cert.cer", version = "4" } }
      },
      {
        name = "staging_api_config_certs_microsoft-staging__pem"
        secret = { secret = "staging_api_config_certs_microsoft-staging__pem",

        items = { path = "cert.pem", version = "4" } }
      },
      {
        name = "staging_api_config_certs_star__crt"
        secret = { secret = "staging_api_config_certs_star__crt",

        items = { path = "cert.crt", version = "4" } }
      },
      {
        name = "staging_api_config_certs_custom-staging__cer"
        secret = { secret = "staging_api_config_certs_custom-staging__cer",

        items = { path = "cert.cer", version = "4" } }
      },
      {
        name = "staging_api_config_certs_custom-staging__pem"
        secret = { secret = "staging_api_config_certs_custom-staging__pem",

        items = { path = "cert.pem", version = "4" } }
      },
      {
        name = "staging_api_config_certs_okta-staging__cer"
        secret = { secret = "staging_api_config_certs_okta-staging__cer",

        items = { path = "cert.cer", version = "4" } }
      },
      {
        name = "staging_api_config_certs_okta-staging__pem"
        secret = { secret = "staging_api_config_certs_okta-staging__pem",

        items = { path = "cert.pem", version = "4" } }
      },
      {
        name = "staging_api_config_certs_onelogin-staging__cer"
        secret = { secret = "staging_api_config_certs_onelogin-staging__cer",

        items = { path = "cert.cer", version = "4" } }
      },
      {
        name = "staging_api_config_certs_onelogin-staging__pem"
        secret = { secret = "staging_api_config_certs_onelogin-staging__pem",

        items = { path = "cert.pem", version = "4" } }
      },
      {
        name = "staging_api_config_certs_rippling-staging__cer"
        secret = { secret = "staging_api_config_certs_rippling-staging__cer",

        items = { path = "cert.cer", version = "4" } }
      },
      {
        name = "staging_api_config_certs_rippling-staging__pem"
        secret = { secret = "staging_api_config_certs_rippling-staging__pem",

        items = { path = "cert.pem", version = "4" } }
      },
      {
        name = "staging_api_config_php-fpm__conf"
        secret = { secret = "staging_api_config_php-fpm__conf",

        items = { path = "php-fpm.conf", version = "4" } }
      },
      {
        name = "staging_api_config_www__conf"
        secret = { secret = "staging_api_config_www__conf",

        items = { path = "www.conf", version = "4" } }
      },
      {
        name = "staging_api_config_zz-docker__conf"
        secret = { secret = "staging_api_config_zz-docker__conf",

        items = { path = "zz-docker.conf", version = "4" } }
      },
      {
        name = "staging_api_config_php__ini"
        secret = { secret = "staging_api_config_php__ini",

        items = { path = "php.ini", version = "4" } }
      },
      {
        name = "staging_api_config_dnsmasq__conf"
        secret = { secret = "staging_api_config_dnsmasq__conf",

        items = { path = "dnsmasq.conf", version = "4" } }
      },
      {
        name = "staging_api-service"
        secret = { secret = "staging_api-service",

        items = { path = "staging_api-service.json", version = "89" } }
      }
    ]
    containers = [
      {
        container_name       = "api"
        container_image      = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-api-gar/rahul-api:staging"
        depends_on_container = ["proxysql-1"]
        ports = {
          container_port = 8080
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
          "PHP_INI_SCAN_DIR"       = "/usr/local/etc/php/conf.d:/app/src/configs/php"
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
          { name = "staging_aws_api-service",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "staging_api-service_mysql-rw",
          mount_path = "/etc/env-secrets.d/40_secrets" },
          { name = "staging_api_config_certs_microsoft-staging__cer",
          mount_path = "/app/src/configs/certs/microsoft-staging-cer" },
          { name = "staging_api_config_certs_microsoft-staging__pem",
          mount_path = "/app/src/configs/certs/microsoft-staging-pem" },
          { name = "staging_api_config_certs_star__crt",
          mount_path = "/app/src/configs/certs/star.staging.services.rahul.com-crt" },
          { name = "staging_api_config_certs_custom-staging__cer",
          mount_path = "/app/src/configs/certs/saml/custom-staging-cer" },
          { name = "staging_api_config_certs_custom-staging__pem",
          mount_path = "/app/src/configs/certs/saml/custom-staging-pem" },
          { name = "staging_api_config_certs_okta-staging__cer",
          mount_path = "/app/src/configs/certs/saml/okta-staging-cer" },
          { name = "staging_api_config_certs_okta-staging__pem",
          mount_path = "/app/src/configs/certs/saml/okta-staging-pem" },
          { name = "staging_api_config_certs_onelogin-staging__cer",
          mount_path = "/app/src/configs/certs/saml/onelogin-staging-cer" },
          { name = "staging_api_config_certs_onelogin-staging__pem",
          mount_path = "/app/src/configs/certs/saml/onelogin-staging-pem" },
          { name = "staging_api_config_certs_rippling-staging__cer",
          mount_path = "/app/src/configs/certs/saml/rippling-staging-cer" },
          { name = "staging_api_config_certs_rippling-staging__pem",
          mount_path = "/app/src/configs/certs/saml/rippling-staging-pem" },
          { name = "staging_api_config_php-fpm__conf",
          mount_path = "/usr/local/etc/php-fpm-cer" },
          { name = "staging_api_config_www__conf",
          mount_path = "/usr/local/etc/php-fpm.d/www-cer" },
          { name = "staging_api_config_zz-docker__conf",
          mount_path = "/usr/local/etc/php-fpm.d/zz-docker-cer" },
          { name = "staging_api_config_php__ini",
          mount_path = "/app/src/configs/php" },
          { name = "staging_api_config_dnsmasq__conf",
          mount_path = "/etc/dnsmasq-cer" },
          { name = "staging_api-service",
          mount_path = "/etc/env-secrets.d/30_secrets" }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/statusz"
            port         = 8080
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
            port         = 8080
            http_headers = []
          }
        }
      },
      {
        container_name  = "proxysql-1"
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-proxysql-gar/proxysql:dev"
        env_vars = {
          "MONITOR_CONFIG_CHANGE" = "false"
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
          { name = "staging_api-proxysql-sidecar",
          mount_path = "/etc/env-secrets.d/20_secrets" },
          { name = "staging_api-service_mysql-rw",
          mount_path = "/etc/env-secrets.d/40_secrets" }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/sync/_statusz"
            port         = 6070
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/sync/_healthz"
            port         = 6070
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

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "api-events-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "api-events-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "api-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "api-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "api-notifications-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "api-notifications-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "RahulNotificationsEmail-Staging" = {
    service_project_id = "rbn-development"
    topic_name         = "RahulNotificationsEmail-Staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# GCS Bucket ---
# ----------------------------------------------------

gcs_bucket = {
  api-staging-bucket = {
    app_name           = "gcp-api-staging-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "api-staging-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  },
  api-media-staging = {
    app_name           = "api-media-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "api-media-staging"
      region      = "us-east4"
    }
    retention_policy = null
  },
  api-documents-staging = {
    app_name           = "api-documents-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "api-documents-staging"
      region      = "us-east4"
    }
    retention_policy = null
  },
}

# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-api-us-east4-neg"

serverless_negs = {
  "dev-api-us-east4-neg" = {                     # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-api-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
host_project_id  = "rahul-management"
certificate_name = "dev-api-cert"
domain_names = [
  "api.rahuldev.co",
]
location = "global"

# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "api"
# domain               = "api.rahuldev.co"
# certificate_map_name = "dev-api-cert-map"
# backend_config = {
#   neg_name = "dev-api-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["api.rahuldev.co"] # Replace with actural path and hostnames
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
name                 = "api"
certificate_map_name = "dev-api-cert-map"
backend_services = {
  "api" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-api-us-east4-neg"
  },
}
default_backend_key = "api"
routing_rules = [
  {
    hostnames           = ["api.rahuldev.co"]
    default_backend_key = "api"
    path_rules = [
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]
