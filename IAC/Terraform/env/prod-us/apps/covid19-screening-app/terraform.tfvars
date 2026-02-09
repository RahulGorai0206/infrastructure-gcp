host_project_id                  = "rahul-management"
service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
 *****************************************/

service_account_configs = {
  covid19-screening-app = {
    service_account_name = "covid19-screening-app-sa"
  }
}

/******************************************
  Details of IAM Bindings
 *****************************************/

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_covid19-screening-app",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_04" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}


pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "production-health-checkpoints"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "scheduler-production-seat-reservation-questionnaire-notifier"
      role       = "roles/pubsub.publisher"
    },
  },
}

/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "covid19-screening-app" = {
    service_name                  = "covid19-screening-app"
    datadog_service_name          = "covid19-screening-app"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "covid19-screening-app-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "covid19-screening-app"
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
        name = "prod_aws_covid19-screening-app"
        secret = {
          secret = "prod_aws_covid19-screening-app",
          items = {
            path    = "prod_aws_covid19-screening-app.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_covid19-screening-app"
        secret = {
          secret = "prod_us_covid19-screening-app",
          items = {
            path    = "prod_us_covid19-screening-app.json",
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron"
        secret = {
          secret = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
          items = {
            path    = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron.json",
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:production"
        container_name  = "covid19-screening-app"
        ports = {
          container_port = 3000
          name           = "http1"
        }
        container_command = []
        container_args    = ["npm", "run", "start:app"]
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          { name       = "prod_aws_covid19-screening-app",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "prod_us_covid19-screening-app",
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          { name       = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 1
          failure_threshold     = 120
          http_get = {
            path         = "/_healthz"
            port         = 3000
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
            port         = 3000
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
  Details of Pub/Sub
 *****************************************/

pubsub_config = {
  "production-health-checkpoints" = {
    service_project_id = "rahul-production-us"
    topic_name         = "production-health-checkpoints"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
  }
}

/******************************************
  Details of Cloud Run Job
 *****************************************/

cloud_run_jobs = {
  "covid19-screening-app-job" = {
    name                          = "covid19-screening-app-job"
    datadog_service_name          = "covid19-screening-app-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-covid19-screening-app-gar/covid19-screening-app:production"
    argument                      = ["npm", "run", "start:batch"]
    cloud_run_deletion_protection = false
    container_command             = []
    volumes = [
      {
        name = "prod_aws_covid19-screening-app"
        secret = {
          secret_name = "prod_aws_covid19-screening-app",
          items = [
            {
              path    = "prod_aws_covid19-screening-app.json",
              version = "latest"
            }
          ]
        }
      },
      {
        name = "prod_us_covid19-screening-app"
        secret = {
          secret_name = "prod_us_covid19-screening-app",
          items = [
            {
              path    = "prod_us_covid19-screening-app.json",
              version = "latest"
            }
          ]
        }
      },
      {
        name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron"
        secret = {
          secret_name = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
          items = [
            {
              path    = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron.json",
              version = "latest"
            }
          ]
        }
      }
    ]
    env_vars = [
      {
        name  = "ENV_SECRETS_CONFIG_DIR"
        value = "/etc/env-secrets.d"
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_covid19-screening-app",
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_covid19-screening-app",
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_covid19-screening-app-cron-health-checkpoint-batch-cron",
        mount_path = "/etc/env-secrets.d/30_secrets"
      }
    ]

    exec = true
    labels = {
      environment = "prod-us",
      purpose     = "covid19-screening-app",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "covid19-screening-app-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"

    vpc_direct_egress = [{
      network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
      subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      tags       = []
    }]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}

/******************************************
   Details of Scheduler Jobs
 *****************************************/

scheduler_jobs = {
  "prod-us-covid19-screening-app" = {
    name                  = "prod-us-covid19-screening-app-scheduler-job"
    region                = "us-east4"
    target_service_name   = "covid19-screening-app-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/45 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

/******************************************
  Details of Serverless Neg Configurations
 *****************************************/

region   = "us-east4"
neg_name = "prod-us-covid19-screening-app-us-east4-neg"

serverless_negs = {
  "prod-us-covid19-screening-app-us-east4-neg" = {
    cloud_run_services = ["covid19-screening-app"]
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-covid19-screening-app-service-cert"
managed_certificates = {
  "prod-us-covid19-screening-app-service-cert-pre-dns-cutover" = {
    domain_name              = "apps.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-covid19-screening-app-service-cert" = {
    domain_name              = "apps.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

address_name            = "prod-us-covid19-screening-app-service-ext-lb-static-ip"
url_map_name            = "prod-us-covid19-screening-app-service-ext-lb"
path_matcher_name       = "prod-us-covid19-screening-app-service-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-covid19-screening-app-service-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-covid19-screening-app-service-ext-lb-forwarding-rule"

default_service_key = "covid19-screening-app-service"

backend_buckets = {}

backend_services = {
  "covid19-screening-app-service" = {
    service_name = "prod-us-covid19-screening-app-service-ext-lb-backend-service"
    neg_name     = "prod-us-covid19-screening-app-neg"
    neg_region   = "us-east4"
    route_rules = [
      {
        priority = 1,
        paths = [
          "/health-checkpoint",
          "/health-checkpoint/",
          "/health-checkpoint/{path=**}"
        ]
      }
    ]
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-covid19-screening-app-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-covid19-screening-app-pre-cutover-int-cert" = {
    domain_name              = "apps-internal.prod-us.rahuldev.co"
    description              = "Certificate for the covid19-screening-app internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-covid19-screening-app-int-cert" = {
    domain_name              = "apps-internal.rahul.com"
    description              = "Certificate for the covid19-screening-app internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

int_default_service_key = "prod-us-covid19-screening-app-us-east4"

backends = {
  "prod-us-covid19-screening-app-us-east4" = {
    serverless_neg_name = "prod-us-covid19-screening-app-neg"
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
