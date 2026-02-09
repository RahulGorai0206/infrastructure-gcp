host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Account
 *****************************************/

service_account_configs = {
  atlas-service = {
    service_account_name = "atlas-service-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_atlas-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_atlas-service",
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
      topic_name = "atlas-production-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "atlas-production-topic-data-topic-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "atlas-production-data-pipeline-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "atlas-production-topic-data-topic-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul-floorplans-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul-floorplans-us-east4",
    role   = "roles/storage.bucketViewer"
  },
  "bucket_iam_member_03" = {
    bucket = "gcp-rahul-images-us-east4",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_04" = {
    bucket = "gcp-rahul-images-us-east4",
    role   = "roles/storage.bucketViewer"
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "atlas-service" = {
    service_name                  = "atlas-service"
    datadog_service_name          = "atlas-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "atlas-service-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "atlas-service"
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
        name = "prod_aws_atlas-service"
        secret = {
          secret = "prod_aws_atlas-service",
          items = {
            path    = "prod_aws_atlas-service.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_atlas-service"
        secret = {
          secret = "prod_us_atlas-service",
          items = {
            path    = "prod_us_atlas-service.json",
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/atlas-service/rahul-atlas-service:production"
        container_name  = "rahul-atlas-service"
        ports = {
          container_port = 8081
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
          "GCP_PROJECT_ID"         = "rahul-production-us"
          "ENVIRONMENT_PROVIDER"   = "GCP"
          "DD_SERVICE"             = "rahul-atlas-service"
        }
        volume_mounts = [
          {
            name       = "prod_aws_atlas-service",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_atlas-service",
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "2Gi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_statusz"
            port         = 8081
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 120
          period_seconds        = 120
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8081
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
  Details Pub-Sub configurations
 *****************************************/

pubsub_config = {
  "atlas-production-topic-data-topic" = {
    service_project_id = "rahul-production-us"
    topic_name         = "atlas-production-topic-data-topic"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "atlas-production-data-pipeline-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "atlas-production-topic-data-topic-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "atlas-production-topic-data-topic-dlq" = {
    topic_name = "atlas-production-topic-data-topic-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "atlas-production-topic-data-topic-dlq-subscription"
      }
    ]
  }
}

/******************************************
  Details of Serverless Neg configurations
 *****************************************/

region = "us-east4"

serverless_negs = {
  "prod-us-atlas-service-us-east4-neg" = {
    cloud_run_services = ["atlas-service"]
  },
  "prod-us-atlas-renderer-us-east4-neg" = {
    cloud_run_services = ["atlas-renderer"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-atlas-service-cert"
managed_certificates = {
  "prod-us-atlas-service-cert-pre-dns-cutover" = {
    domain_name              = "atlas.services.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },

  "prod-us-atlas-service-cert" = {
    domain_name              = "atlas.services.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}


address_name            = "prod-us-atlas-service-ext-lb-static-ip"
url_map_name            = "prod-us-atlas-service-ext-lb"
path_matcher_name       = "prod-us-atlas-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-atlas-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-atlas-service-ext-lb-forwarding-rule"

default_service_key = "atlas-service"

backend_buckets = {}

backend_services = {
  "atlas-service" = {
    service_name = "prod-us-atlas-service-backend-service"
    neg_name     = "prod-us-atlas-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = []
  },
  "atlas-renderer" = {
    service_name = "prod-us-atlas-renderer-backend-service"
    neg_name     = "prod-us-atlas-renderer-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      {
        priority   = 20,
        match_mode = "PATH_TEMPLATE_MATCH"
        paths = [
          "/*/styles/*/*/*/static-floorplan.png",
        ]
      }
    ]
  },
}

/***********************************************
  Details of Google Internal LBs --
************************************************/


int_lb_name = "prod-us-atlas-service-int-lb"


network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-atlas-services-pre-cutover-int-cert" = {
    domain_name              = "atlas-internal.services.prod-us.rahuldev.co"
    description              = "Certificate for the atlas-service internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  },
  "prod-us-atlas-services-int-cert" = {
    domain_name              = "atlas-internal.services.rahul.com"
    description              = "Certificate for the atlas-service internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank"
  }
}

int_default_service_key = "prod-us-atlas-service-us-east4"

backends = {
  "prod-us-atlas-service-us-east4" = {
    serverless_neg_name = "prod-us-atlas-service-us-east4-neg"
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
  },
  "prod-us-atlas-renderer-us-east4" = {
    serverless_neg_name = "prod-us-atlas-renderer-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority   = 20,
        match_mode = "REGEX_MATCH"
        paths = [
          "^/v.*/styles/.*/.*/.*/static-floorplan\\.png$",
        ]
      }
    ]
  },
}
