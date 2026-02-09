host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-federation-visit-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-visit",
      region      = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "federation-visit-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "federation-visit-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

service_account_configs = {
  federation-visit = {
    service_account_name = "federation-visit"
  }

  federation-visit-service-batch-cron = {
    service_account_name = "federation-visit-svc-batch"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "visit-events-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-visit",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-visit",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-visit_cron_visit-service-batch",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-visit" = {
    service_name                  = "dev-federation-visit-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-visit"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-visit@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-visit"
    }
    volumes = [
      {
        name = "staging_aws_federation-visit"
        secret = {
          secret = "staging_aws_federation-visit"
          items = {
            path    = "staging_aws_federation-visit.json"
            version = "2"
          }
        }
      },
      {
        name = "staging_federation-visit"
        secret = {
          secret = "staging_federation-visit"
          items = {
            path    = "staging_federation-visit.json"
            version = "18"
          }
        }
      },
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-visit-gar/rahul-graphql-visit:dev"
        container_name  = "federation-place"
        ports = {
          container_port = 9733
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }

        resources = {
          cpu_idle          = true
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "512Mi"
          }
        }

        volume_mounts = [
          {
            name       = "staging_aws_federation-visit"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-visit"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-federation-visit-service-batch-cron-us-east4" = {
    name                  = "dev-federation-visit-service-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-federation-visit-service-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}

# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-federation-visit-service-batch-cron-us-east4" = {
    name                          = "dev-federation-visit-service-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-visit"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-visit-gar/federation-visit-service-batch-cron:staging-batch-1"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_aws_federation-visit"
        secret = {
          secret_name = "staging_aws_federation-visit"
          items = [
            {
              path    = "staging_aws_federation-visit.json"
              version = "2"
            }
          ]
        }
      },
      {
        name = "staging_federation-visit"
        secret = {
          secret_name = "staging_federation-visit"
          items = [
            {
              path    = "staging_federation-visit.json"
              version = "18"
            }
          ]
        }
      },
      {
        name = "staging_federation-visit_cron_visit-service-batch"
        secret = {
          secret_name = "staging_federation-visit_cron_visit-service-batch"
          items = [
            {
              path    = "staging_federation-visit_cron_visit-service-batch.json"
              version = "4"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_federation-visit"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_federation-visit"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_federation-visit_cron_visit-service-batch"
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
      environment = "dev",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-visit-svc-batch@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
}


# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg-name = "dev-federation-visit-us-east4-neg"

serverless_negs = {
  "dev-federation-visit-us-east4-neg" = {
    cloud_run_services = ["dev-federation-visit-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
