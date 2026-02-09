service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Account
*******************************************/

service_account_configs = {
  platform-pipeline-proxy = {
    service_account_name = "platform-pipeline-proxy-sa"
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_platform-pipeline-proxy",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_platform-pipeline-proxy",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "production-event-pipeline-topic"
      role       = "roles/pubsub.publisher"
    }
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "platform-pipeline-proxy" = {
    service_name                  = "platform-pipeline-proxy"
    datadog_service_name          = "platform-pipeline-proxy"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "platform-pipeline-proxy-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "platform-pipeline-proxy"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_platform-pipeline-proxy"
        secret = {
          secret = "prod_aws_platform-pipeline-proxy"
          items = {
            path    = "prod_aws_platform-pipeline-proxy.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_platform-pipeline-proxy"
        secret = {
          secret = "prod_eu_platform-pipeline-proxy"
          items = {
            path    = "prod_eu_platform-pipeline-proxy.json"
            version = "1"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/platform-pipeline-proxy/staging:production"
        container_name  = "platform-pipeline-proxy"
        ports = {
          container_port = 54322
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
            name       = "prod_aws_platform-pipeline-proxy"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_platform-pipeline-proxy"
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
            port         = 54322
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
            port         = 54322
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1000"
    scaling = {
      min_instance_count = 2
      max_instance_count = 7
    }
  }
}

/************************************************
  Details of Pub Sub
*************************************************/

pubsub_config = {
  "production-event-pipeline-topic" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "production-event-pipeline-topic"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "production-event-pipeline-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = false
      }
    ]
  },
}

/******************************************
  Serverless Neg configurations
*******************************************/

region   = "europe-west3"
neg-name = "prod-eu-platform-pipeline-proxy-eu-west3-neg"

serverless_negs = {
  "prod-eu-platform-pipeline-proxy-eu-west3-neg" = {
    cloud_run_services = ["platform-pipeline-proxy"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-platform-pipeline-proxy-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-platform-pipeline-proxy-pre-cutover-int-cert" = {
    domain_name              = "pipeline-proxy.prod-eu.rahuldev.co"
    description              = "Certificate for the platform-pipeline-proxy internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-platform-pipeline-proxy-int-cert" = {
    domain_name              = "pipeline-proxy.rahul.eu"
    description              = "Certificate for the platform-pipeline-proxy internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-platform-pipeline-proxy-eu-west3"

backends = {
  "prod-eu-platform-pipeline-proxy-eu-west3" = {
    serverless_neg_name = "prod-eu-platform-pipeline-proxy-eu-west3-neg"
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
