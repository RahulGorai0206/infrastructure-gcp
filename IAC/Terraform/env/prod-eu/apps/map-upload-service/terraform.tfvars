service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  map-upload-service = {
    service_account_name = "map-upload-service-sa"
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_map-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_map-upload-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "map-upload-events-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "map-upload-service" = {
    service_name                  = "map-upload-service"
    datadog_service_name          = "map-upload-service"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "map-upload-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "map-upload-service"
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
        name = "prod_aws_map-upload-service"
        secret = {
          secret = "prod_aws_map-upload-service"
          items = {
            path    = "prod_aws_map-upload-service.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_map-upload-service"
        secret = {
          secret = "prod_eu_map-upload-service"
          items = {
            path    = "prod_eu_map-upload-service.json"
            version = "6"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-map-upload-service-gar/map-upload--service:production"
        container_name  = "map-upload-service"
        ports = {
          container_port = 8080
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
            name       = "prod_aws_map-upload-service"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_map-upload-service"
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
  Details of Serverless Neg Configurations
 *****************************************/

region   = "europe-west3"
neg_name = "prod-eu-map-upload-service-neg"

serverless_negs = {
  "prod-eu-map-upload-service-neg" = {
    cloud_run_services = ["map-upload-service"]
  }
}

/******************************************
  Load balancer components configs --
 *******************************************/

certificate_name = "prod-eu-map-upload-service-cert"
managed_certificates = {
  "prod-eu-map-upload-service-cert-pre-dns-cutover" = {
    domain_name              = "maps.prod-eu.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-EU"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-map-upload-service-cert" = {
    domain_name              = "maps.rahul.eu"
    description              = "Production-EU certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

address_name            = "prod-eu-map-upload-service-ext-lb-static-ip"
url_map_name            = "prod-eu-map-upload-service-ext-lb"
path_matcher_name       = "prod-eu-map-upload-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-eu-map-upload-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-eu-map-upload-service-ext-lb-forwarding-rule"

default_service_key = "map-upload-service"

backend_buckets = {}

backend_services = {
  "map-upload-service" = {
    service_name = "prod-eu-map-upload-service-ext-lb-backend-service"
    neg_name     = "prod-eu-map-upload-service-neg"
    neg_region   = "europe-west3"
    route_rules  = []
  }
}


/******************************************
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "map-upload-events-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "map-upload-events-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
  }
}


/******************************************
  Details of Eventarc
 *****************************************/

eventarc_triggers = [
  {
    location = "europe-west3"
    name     = "map-upload-service-prod-trigger-01"
    labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    service_account_email   = "map-upload-service-sa@rahul-production-eu.iam.gserviceaccount.com"
    destination_run_service = "email-sending-event-listener-prod"
    destination_run_region  = "europe-west3"
    destination_run_path    = "/"
    pubsub_topic_name       = "map-upload-events-production"
    event_filter_type       = "google.cloud.pubsub.topic.v1.messagePublished"
  }
]
