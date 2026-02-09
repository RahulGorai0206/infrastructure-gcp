service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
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
    secret_name = "prod_us_federation-custom-resource",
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
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-custom-resource-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-custom-resource"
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
        name = "prod_aws_federation-custom-resource"
        secret = {
          secret = "prod_aws_federation-custom-resource"
          items = {
            path    = "prod_aws_federation-custom-resource.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-custom-resource"
        secret = {
          secret = "prod_us_federation-custom-resource"
          items = {
            path    = "prod_us_federation-custom-resource.json"
            version = "latest"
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
            memory = "1Gi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_federation-custom-resource"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-custom-resource"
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
      max_instance_count = 100 # TODO: Revert to original scaling: 10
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
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production-cron"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_federation-custom-resource"
        secret = {
          secret_name = "prod_aws_federation-custom-resource"
          items = [{
            path    = "prod_aws_federation-custom-resource.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_federation-custom-resource"
        secret = {
          secret_name = "prod_us_federation-custom-resource"
          items = [{
            path    = "prod_us_federation-custom-resource.json"
            version = "latest"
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
        name       = "prod_us_federation-custom-resource"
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
      environment = "prod-us",
      purpose     = "federation-custom-resource",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-custom-resource-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"

    # vpc_direct_egress = [{
    #   network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
    #   subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
    #   tags       = []
    # }]
    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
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
    region                = "us-east4"
    target_service_name   = "federation-custom-resource-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/5 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}


/********************************************
  Details of Serverless Neg Configurations
*********************************************/

region   = "us-east4"
neg_name = "prod-us-federation-custom-resource-us-east4-neg"

serverless_negs = {
  "prod-us-federation-custom-resource-us-east4-neg" = {
    cloud_run_services = ["federation-custom-resource"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-federation-custom-resource-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-federation-custom-resource-pre-cutover-int-cert" = {
    domain_name              = "custom-resource.prod-us.rahuldev.co"
    description              = "Certificate for the federation-custom-resource internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-federation-custom-resource-int-cert" = {
    domain_name              = "custom-resource.rahul.com"
    description              = "Certificate for the federation-custom-resource internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-federation-custom-resource-us-east4"

backends = {
  "prod-us-federation-custom-resource-us-east4" = {
    serverless_neg_name = "prod-us-federation-custom-resource-us-east4-neg"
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
