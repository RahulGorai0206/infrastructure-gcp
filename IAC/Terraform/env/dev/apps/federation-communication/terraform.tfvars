service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "distributions-staging" = {
    topic_name = "distributions-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  "notifications-announcement-staging" = {
    topic_name = "notifications-announcement-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}

# ----------------------------------------------------
# Artifact Registry ---
# ----------------------------------------------------

repo = {
  federation-communication = {
    repo_name   = "dev-us-east4-federation-communication-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-communication",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  federation-communication = {
    service_account_name = "federation-communication"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "notifications-announcement-staging"
      role       = "roles/pubsub.publisher"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-communication",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-communication",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_federation-communication_mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "staging_federation-communication_cron_communication-service-batch",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "staging_federation-communication_cron_expire-pending-survey-response-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_06" = {
    secret_name = "staging_federation-communication_cron_announcement-distributions-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_07" = {
    secret_name = "staging_federation-communication_cron_announcement-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_08" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-communication" = {
    service_name                  = "dev-federation-communication-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-communication"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-communication@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "federation-communication"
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
        name = "staging_aws_federation-communication"
        secret = {
          secret = "staging_aws_federation-communication"
          items = {
            path    = "staging_aws_federation-communication.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-communication"
        secret = {
          secret = "staging_federation-communication"
          items = {
            path    = "staging_federation-communication.json"
            version = "13"
          }
        }
      },
      {
        name = "staging_federation-communication_mysql-ro"
        secret = {
          secret = "staging_federation-communication_mysql-ro"
          items = {
            path    = "staging_federation-communication_mysql-ro.json"
            version = "12"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/federation-communication-service/federation-communication:dev"
        container_name  = "federation-communication"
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
            name       = "staging_aws_federation-communication"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-communication"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_federation-communication_mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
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
          initial_delay_seconds = 10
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
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}



# ----------------------------------------------------
# Cloud Run Jobs ---
# ----------------------------------------------------

cloud_run_jobs = {
  "dev-federation-comm-create-pending-survey-us-east4" = {
    name                          = "dev-federation-comm-create-pending-survey-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-communication"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/federation-communication-cron-create-pending-survey-responses/federation-communication:pending-batch-5"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "fed-communication-secrets-volume-1"
        secret = {
          secret_name = "staging_aws_federation-communication"
          items = [
            {
              path    = "staging_aws_federation-communication.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-2"
        secret = {
          secret_name = "staging_federation-communication"
          items = [
            {
              path    = "staging_federation-communication.json"
              version = "13"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-3"
        secret = {
          secret_name = "staging_federation-communication_cron_communication-service-batch"
          items = [
            {
              path    = "staging_federation-communication_cron_communication-service-batch.json"
              version = "7"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-4"
        secret = {
          secret_name = "staging_federation-communication_mysql-ro"
          items = [
            {
              path    = "staging_federation-communication_mysql-ro.json"
              version = "12"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "fed-communication-secrets-volume-1"
        mount_path = "/etc/env-secrets.d/secrets1"
      },
      {
        name       = "fed-communication-secrets-volume-2"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "fed-communication-secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"
      },
      {
        name       = "fed-communication-secrets-volume-4"
        mount_path = "/etc/env-secrets.d/secrets4"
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
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-federation-comm-expire-pending-survey-resp-us-east4" = {
    name                          = "dev-federation-comm-expire-pending-survey-resp-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/federation-communication-cron-expire-pending-survey-responses/federation-communication:staging-expire-batch-4"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "fed-communication-secrets-volume-1"
        secret = {
          secret_name = "staging_aws_federation-communication"
          items = [
            {
              path    = "staging_aws_federation-communication.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-2"
        secret = {
          secret_name = "staging_federation-communication"
          items = [
            {
              path    = "staging_federation-communication.json"
              version = "13"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-3"
        secret = {
          secret_name = "staging_federation-communication_cron_expire-pending-survey-response-batch-cron"
          items = [
            {
              path    = "staging_federation-communication_cron_expire-pending-survey-response-batch-cron.json"
              version = "6"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-4"
        secret = {
          secret_name = "staging_federation-communication_mysql-ro"
          items = [
            {
              path    = "staging_federation-communication_mysql-ro.json"
              version = "12"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "fed-communication-secrets-volume-1"
        mount_path = "/etc/env-secrets.d/secrets1"
      },
      {
        name       = "fed-communication-secrets-volume-2"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "fed-communication-secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "fed-communication-secrets-volume-4"
        mount_path = "/etc/env-secrets.d/secrets4"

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
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-fed-comm-send-announcement-distribution-us-east4" = {
    name                          = "dev-fed-comm-send-announcement-distribution-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/federation-communication-cron-send-announcement-distribution/federation-communication:staging-announcement-dist-4"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "fed-communication-secrets-volume-1"
        secret = {
          secret_name = "staging_aws_federation-communication"
          items = [
            {
              path    = "staging_aws_federation-communication.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-2"
        secret = {
          secret_name = "staging_federation-communication"
          items = [
            {
              path    = "staging_federation-communication.json"
              version = "13"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-3"
        secret = {
          secret_name = "staging_federation-communication_cron_announcement-distributions-batch-cron"
          items = [
            {
              path    = "staging_federation-communication_cron_announcement-distributions-batch-cron.json"
              version = "6"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-4"
        secret = {
          secret_name = "staging_federation-communication_mysql-ro"
          items = [
            {
              path    = "staging_federation-communication_mysql-ro.json"
              version = "12"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "fed-communication-secrets-volume-1"
        mount_path = "/etc/env-secrets.d/secrets1"
      },
      {
        name       = "fed-communication-secrets-volume-2"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "fed-communication-secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "fed-communication-secrets-volume-4"
        mount_path = "/etc/env-secrets.d/secrets4"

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
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-fed-communication-send-announce-notifi-us-east4" = {
    name                          = "dev-fed-communication-send-announce-notifi-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/federation-communication-cron-send-announcement-notification/federation-communication:staging-announcement-batch-5"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "fed-communication-secrets-volume-1"
        secret = {
          secret_name = "staging_aws_federation-communication"
          items = [
            {
              path    = "staging_aws_federation-communication.json"
              version = "1"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-2"
        secret = {
          secret_name = "staging_federation-communication"
          items = [
            {
              path    = "staging_federation-communication.json"
              version = "13"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-3"
        secret = {
          secret_name = "staging_federation-communication_cron_announcement-batch-cron"
          items = [
            {
              path    = "staging_federation-communication_cron_announcement-batch-cron.json"
              version = "8"
            }
          ]
        }
      },
      {
        name = "fed-communication-secrets-volume-4"
        secret = {
          secret_name = "staging_federation-communication_mysql-ro"
          items = [
            {
              path    = "staging_federation-communication_mysql-ro.json"
              version = "12"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "fed-communication-secrets-volume-1"
        mount_path = "/etc/env-secrets.d/secrets1"
      },
      {
        name       = "fed-communication-secrets-volume-2"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "fed-communication-secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "fed-communication-secrets-volume-4"
        mount_path = "/etc/env-secrets.d/secrets4"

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
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication@rbn-development.iam.gserviceaccount.com"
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
  "dev-federation-comm-create-pending-survey-us-east4" = {
    name                  = "dev-federation-comm-create-pending-survey-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-federation-comm-create-pending-survey-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-federation-comm-expire-pending-survey-resp-us-east4" = {
    name                  = "dev-fed-comm-expire-pending-survey-resp-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-federation-comm-expire-pending-survey-resp-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 */6 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-fed-comm-send-announcement-distribution-us-east4" = {
    name                  = "dev-fed-comm-send-announcement-distribution-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-fed-comm-send-announcement-distribution-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-fed-communication-send-announce-notifi-us-east4" = {
    name                  = "dev-fed-communication-send-announce-notifi-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-fed-communication-send-announce-notifi-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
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
neg-name = "dev-federation-communication-us-east4-neg"

serverless_negs = {
  "dev-federation-communication-us-east4-neg" = {
    cloud_run_services = ["dev-federation-communication-us-east4-cr"]
  },
}

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
