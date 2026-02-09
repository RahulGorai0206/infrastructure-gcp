host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/
service_account_configs = {
  federation-custom-resource-query-builder = {
    service_account_name = "fed-cust-resource-query-build"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-custom-resource-query-builder" = {
    service_name                  = "federation-custom-resource-query-builder"
    datadog_service_name          = "federation-custom-resource-query-builder"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-cust-resource-query-build@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-us"
      purpose = "federation-custom-resource-query-builder"
    }
    volumes = [
      {
        name = "prod_aws_federation-custom-resource-query-builder"
        secret = {
          secret = "prod_aws_federation-custom-resource-query-builder"
          items = {
            path    = "prod_aws_federation-custom-resource-query-builder.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-custom-resource-query-builder"
        secret = {
          secret = "prod_us_federation-custom-resource-query-builder"
          items = {
            path    = "prod_us_federation-custom-resource-query-builder.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production"
        container_name  = "federation-custom-resource-query-builder"
        ports = {
          container_port = 9747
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
            memory = "1Gi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_federation-custom-resource-query-builder"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-custom-resource-query-builder"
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
            port         = 9747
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
            port         = 9747
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 10
    }

  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "custom-resource-production-event-bus" = {
    service_project_id = "rahul-production-us"
    topic_name         = "custom-resource-production-event-bus"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "custom-resource-production-internal-event-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-production-internal-event-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
      {
        name                         = "custom-resource-production-policy-event-queue"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "custom-resource-production-policy-event-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "custom-resource-production-internal-event-dlq" = {
    topic_name = "custom-resource-production-internal-event-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-production-internal-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "custom-resource-production-policy-event-dlq" = {
    topic_name = "custom-resource-production-policy-event-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-production-policy-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  },
  "custom-resource-production-platform-event-dlq" = {
    topic_name = "custom-resource-production-platform-event-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "custom-resource-production-platform-event-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}



pubsub_iam_bindings = {
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "custom-resource-production-internal-event-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}



secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-custom-resource-query-builder",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-custom-resource-query-builder",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


/******************************************
  Details of Serverless Neg Configurations
*********************************************/
neg_name = "prod-us-fed-cust-resource-query-builder-us-east4-neg"

serverless_negs = {
  "prod-us-fed-cust-resource-query-builder-us-east4-neg" = {
    cloud_run_services = ["federation-custom-resource-query-builder"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

region = "us-east4"

int_lb_name = "prod-us-fed-cust-resource-query-builder-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-fed-cust-resource-query-builder-pre-cutover-int-cert" = {
    domain_name              = "crc.services.prod-us.rahuldev.co"
    description              = "Certificate for the federation-custom-resource-query-builder internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-fed-cust-resource-query-builder-int-cert" = {
    domain_name              = "crc.services.rahul.com"
    description              = "Certificate for the federation-custom-resource-query-builder internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-fed-cust-resource-query-builder-us-east4"

backends = {
  "prod-us-fed-cust-resource-query-builder-us-east4" = {
    serverless_neg_name = "prod-us-fed-cust-resource-query-builder-us-east4-neg"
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
