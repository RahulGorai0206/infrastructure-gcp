service_project_id               = "rahul-production-eu"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_eu_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-custom-resource = {
    service_account_name = "federation-custom-resource-sa"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-production-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-custom-resource" = {
    service_name                  = "federation-custom-resource"
    datadog_service_name          = "federation-custom-resource"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-custom-resource-sa@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-eu"
      purpose = "federation-custom-resource"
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
        name = "prod_aws_federation-custom-resource"
        secret = {
          secret = "prod_aws_federation-custom-resource"
          items = {
            path    = "prod_aws_federation-custom-resource.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-custom-resource"
        secret = {
          secret = "prod_eu_federation-custom-resource"
          items = {
            path    = "prod_eu_federation-custom-resource.json"
            version = "6"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production"
        container_name  = "federation-custom-resource"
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
            name       = "prod_aws_federation-custom-resource"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-custom-resource"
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
      min_instance_count = 2
      max_instance_count = 10
    }
  }
}


/******************************************
  Details of Cloud Run Job
*******************************************/

cloud_run_jobs = {
  "federation-custom-resource-job" = {
    name                          = "federation-custom-resource-job"
    datadog_service_name          = "federation-custom-resource-job"
    location                      = "europe-west3"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production-cron"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "prod_aws_federation-custom-resource"
        secret = {
          secret_name = "prod_aws_federation-custom-resource"
          items = [{
            path    = "prod_aws_federation-custom-resource.json"
            version = "4"
          }]
        }
      },
      {
        name = "prod_eu_federation-custom-resource"
        secret = {
          secret_name = "prod_eu_federation-custom-resource"
          items = [{
            path    = "prod_eu_federation-custom-resource.json"
            version = "6"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_federation-custom-resource"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_eu_federation-custom-resource"
        mount_path = "/etc/env-secrets.d/20_secrets"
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
      purpose     = "federation-custom-resource",
      region      = "eu-west3"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-custom-resource-sa@rahul-production-eu.iam.gserviceaccount.com"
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
  Details of Scheduler Jobs
*******************************************/

scheduler_jobs = {
  "federation-custom-resource-job" = {
    name                  = "federation-custom-resource-scheduler"
    region                = "europe-west3"
    target_service_name   = "federation-custom-resource-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/5 * * * *"
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-eu-cloud-scheduler-sa@rahul-production-eu.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "europe-west3"
neg-name = "prod-eu-federation-custom-resource-eu-west3-neg"

serverless_negs = {
  "prod-eu-federation-custom-resource-eu-west3-neg" = {
    cloud_run_services = ["federation-custom-resource"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

name = "prod-eu-federation-custom-resource-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-eu-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"

labels = {
  environment = "prod-eu"
}

managed_certificates = {
  "prod-eu-federation-custom-resource-pre-cutover-int-cert" = {
    domain_name              = "custom-resource.prod-eu.rahuldev.co"
    description              = "Certificate for the federation-custom-resource internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-eu-federation-custom-resource-int-cert" = {
    domain_name              = "custom-resource.rahul.eu"
    description              = "Certificate for the federation-custom-resource internal domain (production)"
    create_validation_record = true
    create_dns_record        = false
    zone_id                  = "blank" # <-- Zone ID for rahul.eu
  }
}

default_service_key = "prod-eu-federation-custom-resource-eu-west3"

backends = {
  "prod-eu-federation-custom-resource-eu-west3" = {
    serverless_neg_name = "prod-eu-federation-custom-resource-eu-west3-neg"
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
