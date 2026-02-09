host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "api-apps" = {
    service_name                  = "api-apps"
    datadog_service_name          = "api-apps"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "api-internal-php8-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "api-apps"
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
        container_image      = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-api-gar/rahul-api:production"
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
            cpu    = "2000m"
            memory = "1Gi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_api-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_api-service-mysql-rw"
            mount_path = "/etc/env-secrets.d/40_secrets"
          },
          {
            name       = "prod_aws_api_config_certs_microsoft-production__cer"
            mount_path = "/app/src/configs/certs/microsoft-production-cer"
          },
          {
            name       = "prod_aws_api_config_certs_microsoft-production__pem"
            mount_path = "/app/src/configs/certs/microsoft-production-pem"
          },
          {
            name       = "prod_us_api-config-certs-star-crt"
            mount_path = "/app/src/configs/certs/star.production.services.rahul.com-crt"
          },
          {
            name       = "prod_aws_api_config_certs_custom-production__cer"
            mount_path = "/app/src/configs/certs/saml/custom-production-cer"
          },
          {
            name       = "prod_aws_api_config_certs_custom-production__pem"
            mount_path = "/app/src/configs/certs/saml/custom-production-pem"
          },
          {
            name       = "prod_aws_api_config_certs_okta-production__cer"
            mount_path = "/app/src/configs/certs/saml/okta-production-cer"
          },
          {
            name       = "prod_aws_api_config_certs_okta-production__pem"
            mount_path = "/app/src/configs/certs/saml/okta-production-pem"
          },
          {
            name       = "prod_aws_api_config_certs_onelogin-production__cer"
            mount_path = "/app/src/configs/certs/saml/onelogin-production-cer"
          },
          {
            name       = "prod_aws_api_config_certs_onelogin-production__pem"
            mount_path = "/app/src/configs/certs/saml/onelogin-production-pem"
          },
          {
            name       = "prod_aws_api_config_certs_rippling-production__cer"
            mount_path = "/app/src/configs/certs/saml/rippling-production-cer"
          },
          {
            name       = "prod_aws_api_config_certs_rippling-production__pem"
            mount_path = "/app/src/configs/certs/saml/rippling-production-pem"
          },
          {
            name       = "prod_aws_api_config_php-fpm__conf"
            mount_path = "/usr/local/etc/php-fpm-cer"
          },
          {
            name       = "prod_aws_api_config_www__conf"
            mount_path = "/usr/local/etc/php-fpm.d/www-cer"
          },
          {
            name       = "prod_aws_api_config_zz-docker__conf"
            mount_path = "/usr/local/etc/php-fpm.d/zz-docker-cer"
          },
          {
            name       = "prod_aws_api_config_php__ini"
            mount_path = "/app/src/configs/php"
          },
          {
            name       = "prod_aws_api_config_dnsmasq__conf"
            mount_path = "/etc/dnsmasq-conf"
          },
          {
            name       = "prod_us_api-service"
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


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-api-apps-us-east4-neg"

serverless_negs = {
  "prod-us-api-apps-us-east4-neg" = {
    cloud_run_services = ["api-apps"]
  },
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-api-apps-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-api-apps-pre-cutover-int-cert" = {
    domain_name              = "api-apps.prod-us.rahuldev.co"
    description              = "Certificate for the api-apps internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-api-apps-int-cert" = {
    domain_name              = "api-apps.rahul.com"
    description              = "Certificate for the api-apps internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-api-apps-us-east4"

backends = {
  "prod-us-api-apps-us-east4" = {
    serverless_neg_name = "prod-us-api-apps-us-east4-neg"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }
    route_rules = [
      {
        priority = 10,
        paths    = ["/*"]
      }
    ]
  }
}
