service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"


/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "api-apps" = {
    service_name                  = "dev-api-apps-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "api-apps"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "api-internal-php8@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "api-apps"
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
        name = "staging_aws_staging_api-service"
        secret = { secret = "staging_aws_staging_api-service",
        items = { path = "staging_aws_staging_api-service.json", version = "6" } }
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
        container_image      = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-api-gar/rahul-api:staging"
        container_name       = "api-apps"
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
          {
            name       = "staging_aws_staging_api-service",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_api-service_mysql-rw",
            mount_path = "/etc/env-secrets.d/40_secrets"
          },
          {
            name       = "staging_api_config_certs_microsoft-staging__cer",
            mount_path = "/app/src/configs/certs/microsoft-staging-cer"
          },
          {
            name       = "staging_api_config_certs_microsoft-staging__pem",
            mount_path = "/app/src/configs/certs/microsoft-staging-pem"
          },
          {
            name       = "staging_api_config_certs_star__crt",
            mount_path = "/app/src/configs/certs/star.staging.services.rahul.com-crt"
          },
          {
            name       = "staging_api_config_certs_custom-staging__cer",
            mount_path = "/app/src/configs/certs/saml/custom-staging-cer"
          },
          {
            name       = "staging_api_config_certs_custom-staging__pem",
            mount_path = "/app/src/configs/certs/saml/custom-staging-pem"
          },
          {
            name       = "staging_api_config_certs_okta-staging__cer",
            mount_path = "/app/src/configs/certs/saml/okta-staging-cer"
          },
          {
            name       = "staging_api_config_certs_okta-staging__pem",
            mount_path = "/app/src/configs/certs/saml/okta-staging-pem"
          },
          {
            name       = "staging_api_config_certs_onelogin-staging__cer",
            mount_path = "/app/src/configs/certs/saml/onelogin-staging-cer"
          },
          {
            name       = "staging_api_config_certs_onelogin-staging__pem",
            mount_path = "/app/src/configs/certs/saml/onelogin-staging-pem"
          },
          {
            name       = "staging_api_config_certs_rippling-staging__cer",
            mount_path = "/app/src/configs/certs/saml/rippling-staging-cer"
          },
          {
            name       = "staging_api_config_certs_rippling-staging__pem",
            mount_path = "/app/src/configs/certs/saml/rippling-staging-pem"
          },
          {
            name       = "staging_api_config_php-fpm__conf",
            mount_path = "/usr/local/etc/php-fpm-cer"
          },
          {
            name       = "staging_api_config_www__conf",
            mount_path = "/usr/local/etc/php-fpm.d/www-cer"
          },
          {
            name       = "staging_api_config_zz-docker__conf",
            mount_path = "/usr/local/etc/php-fpm.d/zz-docker-cer"
          },
          {
            name       = "staging_api_config_php__ini",
            mount_path = "/app/src/configs/php"
          },
          {
            name       = "staging_api_config_dnsmasq__conf",
            mount_path = "/etc/dnsmasq-cer"
          },
          {
            name       = "staging_api-service",
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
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


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "dev-api-apps-us-east4-neg"

serverless_negs = {
  "dev-api-apps-us-east4-neg" = {
    cloud_run_services = ["dev-api-apps-us-east4-cr"]
  },
}

/******************************************
  Details of Google Managed Certs (Int)
*******************************************/
int_certificates = {
  "dev-api-apps-us-east4-int-cert" = {
    domain_name = "api-apps.rahuldev.co"
    description = "Certificate for the api-apps internal domain"
  },
}

/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "dev-api-apps-us-east4-int-lb"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

backends = {
  "dev-api-apps-us-east4" = {
    serverless_neg_name = "dev-api-apps-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
  },
}

int_lb_routing_rules = [
  {
    hosts        = ["api-apps.rahuldev.co"]
    path_matcher = "dev-api-apps-us-east4-pm-01"
    paths = [
      {
        paths   = ["/*"]
        backend = "dev-api-apps-us-east4"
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
