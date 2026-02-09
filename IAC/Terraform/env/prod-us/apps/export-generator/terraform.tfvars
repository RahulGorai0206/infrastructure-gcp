service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  export-generator = {
    service_account_name = "export-generator-sa"
    project_level_roles  = ["roles/pubsub.viewer"]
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

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "insights_exports_pending_queue_production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "rahul_email_queue_production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "pending-exports-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_export-generator",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_export-generator",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
   Details of GCS Bucket
 *****************************************/

gcs_bucket = {
  export-bucket-gcp-production-us = {
    app_name           = "export-bucket-gcp-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "export-bucket-gcp-production-us"
      region      = "us-east4"
    }
    retention_policy = null
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "export-generator" = {
    service_name                  = "export-generator"
    datadog_service_name          = "export-generator"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "export-generator-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "export-generator"
    }
    vpc_access = { # This needs to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_export-generator"
        secret = {
          secret = "prod_aws_export-generator"
          items = {
            path    = "prod_aws_export-generator.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_export-generator"
        secret = {
          secret = "prod_us_export-generator"
          items = {
            path    = "prod_us_export-generator.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-export-generator-gar/export-generator:production"
        container_name  = "export-generator"
        ports = {
          container_port = 11587
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_export-generator"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_export-generator"
            mount_path = "/etc/env-secrets.d/20_secrets"
          }
        ]

        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "1Gi"
          }
        }

        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 11587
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
            port         = 11587
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 1
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }

  }
}

/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

neg_name = "prod-us-export-generator-us-east4-neg"
region   = "us-east4"

serverless_negs = {
  "prod-us-export-generator-us-east4-neg" = {
    cloud_run_services = ["export-generator"]
  },
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-export-generator-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-export-generator-pre-cutover-int-cert" = {
    domain_name              = "export-generator.prod-us.rahuldev.co"
    description              = "Certificate for the export-generator internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-export-generator-int-cert" = {
    domain_name              = "export-generator.rahul.com"
    description              = "Certificate for the export-generator internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-export-generator-us-east4"

backends = {
  "prod-us-export-generator-us-east4" = {
    serverless_neg_name = "prod-us-export-generator-us-east4-neg"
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
