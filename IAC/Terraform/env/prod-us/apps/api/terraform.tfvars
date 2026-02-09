host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Account
*******************************************/

service_account_configs = {
  api = {
    service_account_name = "api-internal-php8-sa"
  }
}

/******************************************
  Details of IAM Bindings
*******************************************/

topic_iam_configs = ["rahul_sync_calendar_queue_topic_production", "rahul_email_queue_production", "desk-checkin-reminders-intake-production", "rahul-notifications-bot-production"]
# subscription_iam_configs = []
gcs_iam_configs = ["gcp-api-prod-us-bucket", "api-media-prod-us", "api-documents-prod-us"]

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_api-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_api-service-mysql-rw",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_api-proxysql-sidecar",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_aws_api_config_certs_microsoft-production__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_aws_api_config_certs_microsoft-production__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_06" = {
    secret_name = "prod_us_api-config-certs-star-crt",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_07" = {
    secret_name = "prod_aws_api_config_certs_custom-production__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_08" = {
    secret_name = "prod_aws_api_config_certs_custom-production__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_09" = {
    secret_name = "prod_aws_api_config_certs_okta-production__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_10" = {
    secret_name = "prod_aws_api_config_certs_okta-production__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_11" = {
    secret_name = "prod_aws_api_config_certs_onelogin-production__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_12" = {
    secret_name = "prod_aws_api_config_certs_onelogin-production__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_13" = {
    secret_name = "prod_aws_api_config_certs_rippling-production__cer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_14" = {
    secret_name = "prod_aws_api_config_certs_rippling-production__pem",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_15" = {
    secret_name = "prod_aws_api_config_php-fpm__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_16" = {
    secret_name = "prod_aws_api_config_www__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_17" = {
    secret_name = "prod_aws_api_config_zz-docker__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_18" = {
    secret_name = "prod_aws_api_config_php__ini",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_19" = {
    secret_name = "prod_aws_api_config_dnsmasq__conf",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_20" = {
    secret_name = "prod_us_api-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_21" = {
    secret_name = "prod_aws_api-service-internal",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_22" = { # Added to follow the sequential numbering in your original map, though it wasn't in the input list.
    secret_name = "prod_us_api-internal",
    role        = "roles/secretmanager.secretAccessor"
  },
  # "secret_iam_member_23" = { # commenting this out as this is not begin used anywhere and giving drift issues
  #  secret_name = "prod_aws_api-service_mysql-rw",
  #  role        = "roles/secretmanager.secretAccessor"
  # },
  "secret_iam_member_24" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "api" = {
    service_name                  = "api"
    datadog_service_name          = "api"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "api-internal-php8-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "api"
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
        name = "prod_aws_api-service"
        secret = { secret = "prod_aws_api-service",

        items = { path = "prod_aws_api-service.json", version = "latest" } }
      },
      {
        name = "prod_us_api-service-mysql-rw"
        secret = { secret = "prod_us_api-service-mysql-rw",

        items = { path = "prod_us_api-service-mysql-rw.json", version = "latest" } }
      },
      {
        name = "prod_us_api-proxysql-sidecar"
        secret = { secret = "prod_us_api-proxysql-sidecar",

        items = { path = "prod_us_api-proxysql-sidecar.json", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_microsoft-production__cer"
        secret = { secret = "prod_aws_api_config_certs_microsoft-production__cer",

        items = { path = "cert.cer", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_microsoft-production__pem"
        secret = { secret = "prod_aws_api_config_certs_microsoft-production__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "prod_us_api-config-certs-star-crt"
        secret = { secret = "prod_us_api-config-certs-star-crt",

        items = { path = "cert.crt", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_custom-production__cer"
        secret = { secret = "prod_aws_api_config_certs_custom-production__cer",

        items = { path = "cert.cer", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_custom-production__pem"
        secret = { secret = "prod_aws_api_config_certs_custom-production__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_okta-production__cer"
        secret = { secret = "prod_aws_api_config_certs_okta-production__cer",

        items = { path = "cert.cer", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_okta-production__pem"
        secret = { secret = "prod_aws_api_config_certs_okta-production__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_onelogin-production__cer"
        secret = { secret = "prod_aws_api_config_certs_onelogin-production__cer",

        items = { path = "cert.cer", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_onelogin-production__pem"
        secret = { secret = "prod_aws_api_config_certs_onelogin-production__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_rippling-production__cer"
        secret = { secret = "prod_aws_api_config_certs_rippling-production__cer",

        items = { path = "cert.cer", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_certs_rippling-production__pem"
        secret = { secret = "prod_aws_api_config_certs_rippling-production__pem",

        items = { path = "cert.pem", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_php-fpm__conf"
        secret = { secret = "prod_aws_api_config_php-fpm__conf",

        items = { path = "php-fpm.conf", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_www__conf"
        secret = { secret = "prod_aws_api_config_www__conf",

        items = { path = "www.conf", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_zz-docker__conf"
        secret = { secret = "prod_aws_api_config_zz-docker__conf",

        items = { path = "zz-docker.conf", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_php__ini"
        secret = { secret = "prod_aws_api_config_php__ini",

        items = { path = "php.ini", version = "latest" } }
      },
      {
        name = "prod_aws_api_config_dnsmasq__conf"
        secret = { secret = "prod_aws_api_config_dnsmasq__conf",

        items = { path = "dnsmasq.conf", version = "latest" } }
      },
      {
        name = "prod_us_api-service"
        secret = { secret = "prod_us_api-service",

        items = { path = "prod_us_api-service.json", version = "latest" } }
      }
    ]
    containers = [
      {
        container_name       = "api"
        container_image      = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-api-gar/rahul-api:production"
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
            cpu    = "2000m"
            memory = "1Gi"
          }
        }
        volume_mounts = [
          { name = "prod_aws_api-service",
          mount_path = "/etc/env-secrets.d/01_secrets" },
          { name = "prod_us_api-service-mysql-rw",
          mount_path = "/etc/env-secrets.d/40_secrets" },
          { name = "prod_aws_api_config_certs_microsoft-production__cer",
          mount_path = "/app/src/configs/certs/microsoft-production-cer" },
          { name = "prod_aws_api_config_certs_microsoft-production__pem",
          mount_path = "/app/src/configs/certs/microsoft-production-pem" },
          { name = "prod_us_api-config-certs-star-crt",
          mount_path = "/app/src/configs/certs/star.production.services.rahul.com-crt" },
          { name = "prod_aws_api_config_certs_custom-production__cer",
          mount_path = "/app/src/configs/certs/saml/custom-production-cer" },
          { name = "prod_aws_api_config_certs_custom-production__pem",
          mount_path = "/app/src/configs/certs/saml/custom-production-pem" },
          { name = "prod_aws_api_config_certs_okta-production__cer",
          mount_path = "/app/src/configs/certs/saml/okta-production-cer" },
          { name = "prod_aws_api_config_certs_okta-production__pem",
          mount_path = "/app/src/configs/certs/saml/okta-production-pem" },
          { name = "prod_aws_api_config_certs_onelogin-production__cer",
          mount_path = "/app/src/configs/certs/saml/onelogin-production-cer" },
          { name = "prod_aws_api_config_certs_onelogin-production__pem",
          mount_path = "/app/src/configs/certs/saml/onelogin-production-pem" },
          { name = "prod_aws_api_config_certs_rippling-production__cer",
          mount_path = "/app/src/configs/certs/saml/rippling-production-cer" },
          { name = "prod_aws_api_config_certs_rippling-production__pem",
          mount_path = "/app/src/configs/certs/saml/rippling-production-pem" },
          { name = "prod_aws_api_config_php-fpm__conf",
          mount_path = "/usr/local/etc/php-fpm-cer" },
          { name = "prod_aws_api_config_www__conf",
          mount_path = "/usr/local/etc/php-fpm.d/www-cer" },
          { name = "prod_aws_api_config_zz-docker__conf",
          mount_path = "/usr/local/etc/php-fpm.d/zz-docker-cer" },
          { name = "prod_aws_api_config_php__ini",
          mount_path = "/app/src/configs/php" },
          { name = "prod_aws_api_config_dnsmasq__conf",
          mount_path = "/etc/dnsmasq-cer" },
          { name = "prod_us_api-service",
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-proxysql-gar/proxysql:production"
        env_vars = {
          "MONITOR_CONFIG_CHANGE" = "false"
        }
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }
        volume_mounts = [
          { name = "prod_us_api-proxysql-sidecar",
          mount_path = "/etc/env-secrets.d/20_secrets" },
          { name = "prod_us_api-service-mysql-rw",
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}

/******************************************
  Details of PubSub
*******************************************/

pubsub_config = {
  "api-events-prod-us" = {
    service_project_id = "rahul-production-us"
    topic_name         = "api-events-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "api-prod-us" = {
    service_project_id = "rahul-production-us"
    topic_name         = "api-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "api-notifications-prod-us" = {
    service_project_id = "rahul-production-us"
    topic_name         = "api-notifications-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "RahulNotificationsEmail-prod-us" = {
    service_project_id = "rahul-production-us"
    topic_name         = "RahulNotificationsEmail-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  },
  "production-platform-devices-status-prod-us" = {
    service_project_id = "rahul-production-us"
    topic_name         = "production-platform-devices-status"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

/******************************************
  Serverless Neg configurations
*******************************************/

region   = "us-east4"
neg_name = "prod-us-api-us-east4-neg"

serverless_negs = {
  "prod-us-api-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["api"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-api-cert"
managed_certificates = {
  "prod-us-api-cert-pre-dns-cutover" = {
    domain_name              = "api.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-api-cert" = {
    domain_name              = "api.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-api-alb-cert" = {
    domain_name              = "api-alb.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

address_name            = "prod-us-api-ext-lb-static-ip"
url_map_name            = "prod-us-api-ext-lb"
path_matcher_name       = "prod-us-api-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-api-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-api-ext-lb-forwarding-rule"

default_service_key = "api"

backend_buckets = {}

backend_services = {
  "api" = {
    service_name = "prod-us-api-ext-lb-backend-service"
    neg_name     = "prod-us-api-us-east4-neg"
    neg_region   = "us-east4"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }
    route_rules = []
  },

  "device-status" = {
    service_name = "prod-us-device-status-backend-service"
    neg_name     = "prod-us-device-status-us-east4-neg"
    neg_region   = "us-east4"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }

    route_rules = [
      {
        priority = 10,
        paths = [
          "/v1.00/devices/*/status",
          "/v1.00/devices/*/status/{path=**}"
        ]
      }
    ]
  },
  "rooms" = {
    service_name = "prod-us-rooms-service-backend-service"
    neg_name     = "prod-us-rooms-service-us-east4-neg"
    neg_region   = "us-east4"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }

    route_rules = [
      {
        priority = 20,
        paths = [
          "/v1.00/spaces/*/calendar",
          "/v1.00/spaces/*/calendar/{path=**}"
        ],
        weighted_backends = [
          {
            backend_key = "api"
            weight      = 0
          },
          {
            backend_key = "rooms"
            weight      = 100
          }
        ]
      }
    ]
  }
}


# prefix               = "prod-us"
# name                 = "api"
# certificate_map_name = "prod-us-api-cert-map"
# backend_services = {
#   "api" = {
#     protocol   = "HTTP"
#     enable_cdn = false
#     region     = "us-east4"
#     neg_name   = "prod-us-api-us-east4-neg"
#   },
# }
# default_backend_key = "api"
# routing_rules = [
#   {
#     hostnames = ["api.prod-us.rahuldev.co"]
#     default_backend_key = "api"
#     path_rules = [
#     ]
#     path_redirects       = []
#     backend_bucket_paths = []
#   }
# ]

/******************************************
  Details of GCS Bucket
*******************************************/

gcs_bucket = {
  api-prod-us-bucket = {
    app_name           = "gcp-api-prod-us-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "api-prod-us-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  },
  api-media-prod-us = {
    app_name           = "api-media-prod-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "api-media-prod-us"
      region      = "us-east4"
    }
    retention_policy = null
  },
  api-documents-prod-us = {
    app_name           = "api-documents-prod-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "api-documents-prod-us"
      region      = "us-east4"
    }
    retention_policy = null
  },
}
