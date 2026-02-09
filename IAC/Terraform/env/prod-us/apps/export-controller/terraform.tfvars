service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  export-controller = {
    service_account_name = "export-controller-sa"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-exports-production-us",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-exports-production-us",
    role   = "roles/storage.bucketViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_export-controller",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_export-controller",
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
      topic_name = "insights_exports_pending_queue_production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "insights_exports_pending_queue_production_dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "pending-exports-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "insights_exports_pending_queue_production_dlq_subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "export-controller" = {
    service_name                  = "export-controller"
    datadog_service_name          = "export-controller"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-controller-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "export-controller"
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
        name = "prod_aws_export-controller"
        secret = {
          secret = "prod_aws_export-controller"
          items = {
            path    = "prod_aws_export-controller.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_export-controller"
        secret = {
          secret = "prod_us_export-controller"
          items = {
            path    = "prod_us_export-controller.json"
            version = "latest"
          }
        }
      },
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-controller-gar/export-controller:production"
        container_name  = "export-controller"
        ports = {
          container_port = 7644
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
            name       = "prod_aws_export-controller"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_export-controller"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 7644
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
            port         = 7644
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 4
    }

  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "insights_exports_pending_queue_production" = {
    topic_name = "insights_exports_pending_queue_production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "pending-exports-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "insights_exports_pending_queue_production_dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "insights_exports_pending_queue_production_dlq" = {
    topic_name = "insights_exports_pending_queue_production_dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "insights_exports_pending_queue_production_dlq_subscription"
      }
    ]
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-export-controller-us-east4-neg"

serverless_negs = {
  "prod-us-export-controller-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["export-controller"] # supply respective cloud run services
  },
}


/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-export-controller-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-export-controller-pre-cutover-int-cert" = {
    domain_name              = "export-controller.prod-us.rahuldev.co"
    description              = "Certificate for the export-controller internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-export-controller-int-cert" = {
    domain_name              = "export-controller.rahul.com"
    description              = "Certificate for the export-controller internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-export-controller-us-east4"

backends = {
  "prod-us-export-controller-us-east4" = {
    serverless_neg_name = "prod-us-export-controller-us-east4-neg"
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
