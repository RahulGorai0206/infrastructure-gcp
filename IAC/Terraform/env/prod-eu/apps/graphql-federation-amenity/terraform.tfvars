host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  graphql-federation-amenity = {
    service_account_name = "graphql-federation-amenity-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-amenity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-amenity",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_federation-amenity-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "graphql-federation-amenity" = {
    service_name                  = "graphql-federation-amenity"
    datadog_service_name          = "graphql-federation-amenity"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "graphql-federation-amenity-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "graphql-federation-amenity"
    }
    volumes = [
      {
        name = "prod_aws_federation-amenity"
        secret = {
          secret = "prod_aws_federation-amenity"
          items = {
            path    = "prod_aws_federation-amenity.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-amenity"
        secret = {
          secret = "prod_eu_federation-amenity"
          items = {
            path    = "prod-eu-federation-amenity.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-amenity-mysql-ro"
        secret = {
          secret = "prod_eu_federation-amenity-mysql-ro"
          items = {
            path    = "prod_eu_federation-amenity-mysql-ro.json"
            version = "3"
          }
        }
      },
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-amenity-gar/rahul-graphql-amenity:production"
        container_name  = "graphql-federation-amenity"
        ports = {
          container_port = 9741
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [

          {
            name       = "prod_aws_federation-amenity"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-amenity"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_eu_federation-amenity-mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
        ]

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 9741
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
            port         = 9741
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 7
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

neg-name = "prod-eu-graphql-federation-amenity-eu-west3-neg"
region   = "europe-west3"
serverless_negs = {
  "prod-eu-graphql-federation-amenity-eu-west3-neg" = {
    cloud_run_services = ["graphql-federation-amenity"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-graphql-federation-amenity-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-graphql-federation-amenity-pre-cutover-int-cert" = {
    domain_name              = "amenity.prod-eu.rahuldev.co"
    description              = "Certificate for the graphql-federation-amenity internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-graphql-federation-amenity-int-cert" = {
    domain_name              = "amenity.rahul.eu"
    description              = "Certificate for the graphql-federation-amenity internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-graphql-federation-amenity-eu-west3"

backends = {
  "prod-eu-graphql-federation-amenity-eu-west3" = {
    serverless_neg_name = "prod-eu-graphql-federation-amenity-eu-west3-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 10,
        paths    = ["/*"]
      }
    ]
  }
}
