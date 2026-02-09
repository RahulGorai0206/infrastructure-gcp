host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

certificate_name = "prod-eu-federation-workflow-int-cert"
domain_names     = ["workflow.prod-eu.rahuldev.co"]

service_account_configs = {
  federation-workflow = {
    service_account_name = "federation-workflow-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-workflow",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-workflow",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-workflow" = {
    service_name                  = "federation-workflow"
    datadog_service_name          = "federation-workflow"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-workflow-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-workflow"
    }
    volumes = [
      {
        name = "prod_aws_federation-workflow"
        secret = {
          secret = "prod_aws_federation-workflow"
          items = {
            path    = "prod_aws_federation-workflow.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-workflow"
        secret = {
          secret = "prod_eu_federation-workflow"
          items = {
            path    = "prod_eu_federation-workflow.json"
            version = "6"
          }
        }
      }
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-workflow-gar/federation-workflow:production"
        container_name  = "federation-workflow"
        ports = {
          container_port = 9733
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
            name       = "prod_aws_federation-workflow"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-workflow"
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
            port         = 9733
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 60
          timeout_seconds       = 2
          period_seconds        = 60
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9733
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

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "workflow-events-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "workflow-events-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

neg-name = "prod-eu-federation-workflow-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-workflow-eu-west3-neg" = {
    cloud_run_services = ["federation-workflow"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name   = "prod-eu-federation-workflow-int-lb"
region = "europe-west3"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-workflow-pre-cutover-int-cert" = {
    domain_name              = "workflow.prod-eu.rahuldev.co"
    description              = "Certificate for the federation-workflow internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-workflow-int-cert" = {
    domain_name              = "workflow.rahul.eu"
    description              = "Certificate for the federation-workflow internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-workflow-eu-west3"

backends = {
  "prod-eu-federation-workflow-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-workflow-eu-west3-neg"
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
