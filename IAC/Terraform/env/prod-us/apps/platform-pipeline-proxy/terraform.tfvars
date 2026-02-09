service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_platform-pipeline-proxy",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "platform-pipeline-proxy-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "platform-pipeline-proxy"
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
        name = "prod_aws_platform-pipeline-proxy"
        secret = {
          secret = "prod_aws_platform-pipeline-proxy"
          items = {
            path    = "prod_aws_platform-pipeline-proxy.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_platform-pipeline-proxy"
        secret = {
          secret = "prod_us_platform-pipeline-proxy"
          items = {
            path    = "prod_us_platform-pipeline-proxy.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/platform-pipeline-proxy/production:production"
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
            name       = "prod_us_platform-pipeline-proxy"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 7
    }

  }
}

/************************************************
  Details of Pub Sub
*************************************************/

pubsub_config = {
  "production-event-pipeline-topic" = {
    service_project_id = "rahul-production-us"
    topic_name         = "production-event-pipeline-topic"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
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

region   = "us-east4"
neg_name = "prod-us-platform-pipeline-proxy-us-east4-neg"

serverless_negs = {
  "prod-us-platform-pipeline-proxy-us-east4-neg" = {
    cloud_run_services = ["platform-pipeline-proxy"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-platform-pipeline-proxy-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-platform-pipeline-proxy-pre-cutover-int-cert" = {
    domain_name              = "pipeline-proxy.prod-us.rahuldev.co"
    description              = "Certificate for the platform-pipeline-proxy internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-platform-pipeline-proxy-int-cert" = {
    domain_name              = "pipeline-proxy.rahul.com"
    description              = "Certificate for the platform-pipeline-proxy internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-platform-pipeline-proxy-us-east4"

backends = {
  "prod-us-platform-pipeline-proxy-us-east4" = {
    serverless_neg_name = "prod-us-platform-pipeline-proxy-us-east4-neg"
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
