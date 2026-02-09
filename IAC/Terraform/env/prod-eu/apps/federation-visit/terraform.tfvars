host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-eu"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-visit = {
    service_account_name = "federation-visit-sa"
  }

  federation-visit-service-batch-cron = {
    service_account_name = "federation-visit-svc-batch-sa"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "federation-visit-production"
      role       = "roles/pubsub.publisher"
    }
    "topic-publisher-02" = {
      topic_name = "visit-events-production"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-visit",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-visit",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_eu_federation-visit-cron-visit-service-batch",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-visit" = {
    service_name                  = "federation-visit"
    datadog_service_name          = "federation-visit"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-visit-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-visit"
    }
    volumes = [
      {
        name = "prod_aws_federation-visit"
        secret = {
          secret = "prod_aws_federation-visit"
          items = {
            path    = "prod_aws_federation-visit.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-visit"
        secret = {
          secret = "prod_eu_federation-visit"
          items = {
            path    = "prod_eu_federation-visit.json"
            version = "8"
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-visit-gar/rahul-graphql-visit:production"
        container_name  = "federation-place"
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
            name       = "prod_aws_federation-visit"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-visit"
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
          period_seconds        = 15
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
  Details of Scheduler Jobs
*******************************************/

scheduler_jobs = {
  "federation-visit-service-batch-job" = {
    name                  = "federation-visit-service-batch-job-scheduler"
    region                = "europe-west3"
    target_service_name   = "federation-visit-service-batch-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of Cloud Run Jobs
*******************************************/

cloud_run_jobs = {
  "federation-visit-service-batch-job" = {
    name                          = "federation-visit-service-batch-job"
    datadog_service_name          = "federation-visit-service-batch-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-visit-gar/federation-visit-service-batch-cron:production"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_aws_federation-visit"
        secret = {
          secret_name = "prod_aws_federation-visit"
          items = [
            {
              path    = "prod_aws_federation-visit.json"
              version = "4"
            }
          ]
        }
      },
      {
        name = "prod_eu_federation-visit"
        secret = {
          secret_name = "prod_eu_federation-visit"
          items = [
            {
              path    = "prod_eu_federation-visit.json"
              version = "7"
            }
          ]
        }
      },
      {
        name = "prod_eu_federation-visit-cron-visit-service-batch"
        secret = {
          secret_name = "prod_eu_federation-visit-cron-visit-service-batch"
          items = [
            {
              path    = "prod_eu_federation-visit-cron-visit-service-batch.json"
              version = "1"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_federation-visit"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_eu_federation-visit"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_eu_federation-visit-cron-visit-service-batch"
        mount_path = "/etc/env-secrets.d/secrets3"
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    exec = true
    labels = {
      environment = "prod-eu",
      region      = "eu-west3"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-visit-svc-batch-sa@rahul-production-eu.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
  }
}

/******************************************
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "federation-visit-production" = {
    service_project_id = "rahul-production-eu"
    topic_name         = "federation-visit-production"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
    }
    pull_subscriptions = [
      {
        name                         = "federation-visit-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "federation-visit-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      }
    ]
  },
  "federation-visit-production-dlq" = {
    topic_name = "federation-visit-production-dlq"
    topic_labels = {
      env    = "prod-eu"
      region = "eu-west3"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "federation-visit-production-dlq-subscription"
      }
    ]
  }
}

/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg-name = "prod-eu-federation-visit-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-visit-eu-west3-neg" = {
    cloud_run_services = ["federation-visit"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-federation-visit-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-visit-pre-cutover-int-cert" = {
    domain_name              = "visit.prod-eu.rahuldev.co"
    description              = "Certificate for the federation-visit internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-visit-int-cert" = {
    domain_name              = "visit.rahul.eu"
    description              = "Certificate for the federation-visit internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-visit-eu-west3"

backends = {
  "prod-eu-federation-visit-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-visit-eu-west3-neg"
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
