service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  federation-custom-resource = {
    repo_name   = "dev-us-east4-federation-custom-resource-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-custom-resource",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-custom-resource = {
    service_account_name = "federation-custom-resource"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-staging-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-custom-resource",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
  "secret_iam_member_04" = {
    secret_name = "staging_federation-custom-resource_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource" = {
    service_name                  = "dev-federation-custom-resource-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-custom-resource"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-custom-resource@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-custom-resource"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_federation-custom-resource"
        secret = {
          secret = "staging_aws_federation-custom-resource"
          items = {
            path    = "staging_aws_federation-custom-resource.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-custom-resource"
        secret = {
          secret = "staging_federation-custom-resource"
          items = {
            path    = "staging_federation-custom-resource.json"
            version = "22"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:dev"
        container_name  = "federation-custom-resource"
        ports = {
          container_port = 9747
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
            name       = "staging_aws_federation-custom-resource"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-custom-resource"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}


# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-federation-custom-resource-us-east4" = {
    name                          = "dev-federation-custom-resource-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-custom-resource"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource-cron:staging-3"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_aws_federation-custom-resource"
        secret = {
          secret_name = "staging_aws_federation-custom-resource"
          items = [
            {
              path    = "staging_aws_federation-custom-resource.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "staging_federation-custom-resource"
        secret = {
          secret_name = "staging_federation-custom-resource"
          items = [
            {
              path    = "staging_federation-custom-resource.json"
              version = "22"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_federation-custom-resource"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_federation-custom-resource"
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
      environment = "dev",
      purpose     = "federation-custom-resource",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-custom-resource@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"

    # vpc_direct_egress = [{
    #   network    = "projects/rahul-management/global/networks/dev-main-vpc"
    #   subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
    #   tags       = []
    # }]
    vpc_access = { # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }

  "dev-federation-custom-resource-rebuild-projections-us-east4" = {
    name                          = "dev-federation-custom-resource-rebuild-prj-us-east4-cr-job"
    datadog_service_name          = "federation-custom-resource-rebuild-projections"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/custom-resource:dev-rebuild-projections"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_aws_federation-custom-resource"
        secret = {
          secret_name = "staging_aws_federation-custom-resource"
          items = [
            {
              path    = "staging_aws_federation-custom-resource.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "staging_federation-custom-resource"
        secret = {
          secret_name = "staging_federation-custom-resource"
          items = [
            {
              path    = "staging_federation-custom-resource.json"
              version = "22"
            }
          ]
        }
      },
      {
        name = "staging_federation-custom-resource_mysql-ro"
        secret = {
          secret_name = "staging_federation-custom-resource_mysql-ro"
          items = [
            {
              path    = "staging_federation-custom-resource_mysql-ro.json"
              version = "2"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_federation-custom-resource"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_federation-custom-resource"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_federation-custom-resource_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_mysql"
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
      purpose     = "federation-custom-resource",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-custom-resource@rbn-development.iam.gserviceaccount.com"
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

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-federation-custom-resource-us-east4" = {
    name                  = "dev-federation-custom-resource-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-federation-custom-resource-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/5 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
}



# ------------------------------------------------------------------
# Serverless Neg configurations
# ------------------------------------------------------------------

region   = "us-east4"
neg_name = "dev-federation-custom-resource-us-east4-neg"

serverless_negs = {
  "dev-federation-custom-resource-us-east4-neg" = {
    cloud_run_services = ["dev-federation-custom-resource-us-east4-cr"]
  },
}
