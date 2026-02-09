service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-draft = {
    service_account_name = "federation-draft-sa"
  }
}



pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "draft-event-listener-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "draft-event-listener-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

pubsub_config = {
  "draft-event-listener-production" = {
    topic_name   = "draft-event-listener-production"
    create_topic = true
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "draft-event-listener-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "draft-event-listener-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "federation-draft-sa@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  },
  "draft-event-listener-production-dlq" = {
    topic_name   = "draft-event-listener-production-dlq"
    create_topic = true
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "draft-event-listener-production-dlq-subscription"
        service_account = "federation-draft-sa@rahul-production-us.iam.gserviceaccount.com"
      }
    ]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_federation-draft",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_us_federation-draft-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-draft" = {
    service_name                  = "federation-draft"
    datadog_service_name          = "federation-draft"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-draft-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-draft"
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
        name = "prod_aws_federation-draft"
        secret = {
          secret = "prod_aws_federation-draft"
          items = {
            path    = "prod_aws_federation-draft.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-draft"
        secret = {
          secret = "prod_us_federation-draft"
          items = {
            path    = "prod_us_federation-draft.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-draft-mysql-ro"
        secret = {
          secret = "prod_us_federation-draft-mysql-ro"
          items = {
            path    = "prod_us_federation-draft-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-draft-gar/federation-draft:production"
        container_name  = "federation-draft"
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
            memory = "512Mi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_federation-draft"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-draft"
            mount_path = "/etc/env-secrets.d/30_secrets"
          },
          {
            name       = "prod_us_federation-draft-mysql-ro"
            mount_path = "/etc/env-secrets.d/40_secrets"
          }
        ]

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 8
    }

  }
}

# /********************************************
#   Details of Serverless Neg Configurations
# *********************************************/

region   = "us-east4"
neg_name = "prod-us-federation-draft-us-east4-neg"

serverless_negs = {
  "prod-us-federation-draft-us-east4-neg" = {
    cloud_run_services = ["federation-draft"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-federation-draft-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-federation-draft-pre-cutover-int-cert" = {
    domain_name              = "draft.prod-us.rahuldev.co"
    description              = "Certificate for the federation-draft internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-federation-draft-int-cert" = {
    domain_name              = "draft.rahul.com"
    description              = "Certificate for the federation-draft internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

default_service_key = "prod-us-federation-draft-us-east4"

backends = {
  "prod-us-federation-draft-us-east4" = {
    serverless_neg_name = "prod-us-federation-draft-us-east4-neg"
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
