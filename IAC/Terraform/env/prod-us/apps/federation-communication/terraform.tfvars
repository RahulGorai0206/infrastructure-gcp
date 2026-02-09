service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-communication = {
    service_account_name = "federation-communication-sa"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "notifications-announcement-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "distributions-production"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-03" = {
      topic_name = "notifications-activity-production"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      subscription_name = "notifications-announcement-production-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-communication",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_us_federation-communication",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "prod_us_federation-communication-mysql-ro",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_04" = {
    secret_name = "prod_us_federation-communication-cron-communication-service-batch",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_05" = {
    secret_name = "prod_us_federation-communication-cron-expire-pending-survey-response-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_06" = {
    secret_name = "prod_us_federation-communication-cron-announcement-distributions-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_07" = {
    secret_name = "prod_us_federation-communication-cron-announcement-batch-cron",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_08" = {
    secret_name = "prod_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "federation-communication" = {
    service_name                  = "federation-communication"
    datadog_service_name          = "federation-communication"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-communication-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "federation-communication"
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
        name = "prod_aws_federation-communication"
        secret = {
          secret = "prod_aws_federation-communication"
          items = {
            path    = "prod_aws_federation-communication.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-communication"
        secret = {
          secret = "prod_us_federation-communication"
          items = {
            path    = "prod_us_federation-communication.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_federation-communication-mysql-ro"
        secret = {
          secret = "prod_us_federation-communication-mysql-ro"
          items = {
            path    = "prod_us_federation-communication-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/rahul-graphql-communication:production"
        container_name  = "federation-communication"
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
            name       = "prod_aws_federation-communication"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_federation-communication"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_federation-communication-mysql-ro"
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
    max_instance_request_concurrency = "100"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }

  }
}



/******************************************
  Details of Cloud Run Jobs
*******************************************/

cloud_run_jobs = {
  "federation-comm-create-pending-survey-job" = {
    name                          = "federation-comm-create-pending-survey-job"
    datadog_service_name          = "federation-comm-create-pending-survey-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/rahul-graphql-communication:production-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "secrets-volume-1"
        secret = {
          secret_name = "prod_aws_federation-communication"
          items = [
            {
              path    = "prod_aws_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-2"
        secret = {
          secret_name = "prod_us_federation-communication"
          items = [
            {
              path    = "prod_us_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-3"
        secret = {
          secret_name = "prod_us_federation-communication-cron-communication-service-batch"
          items = [
            {
              path    = "prod_us_federation-communication-cron-communication-service-batch.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-4"
        secret = {
          secret_name = "prod_us_federation-communication-mysql-ro"
          items = [
            {
              path    = "prod_us_federation-communication-mysql-ro.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "secrets-volume-1"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "secrets-volume-2"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"
      },
      {
        name       = "secrets-volume-4"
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
      environment = "prod-us",
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    cpu_idle = false
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "federation-comm-expire-pending-survey-resp-job" = {
    name                          = "federation-comm-expire-pending-survey-resp-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/rahul-graphql-communication:production-expire-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "secrets-volume-1"
        secret = {
          secret_name = "prod_aws_federation-communication"
          items = [
            {
              path    = "prod_aws_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-2"
        secret = {
          secret_name = "prod_us_federation-communication"
          items = [
            {
              path    = "prod_us_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-3"
        secret = {
          secret_name = "prod_us_federation-communication-cron-expire-pending-survey-response-batch-cron"
          items = [
            {
              path    = "prod_us_federation-communication-cron-expire-pending-survey-response-batch-cron.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-4"
        secret = {
          secret_name = "prod_us_federation-communication-mysql-ro"
          items = [
            {
              path    = "prod_us_federation-communication-mysql-ro.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "secrets-volume-1"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "secrets-volume-2"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "secrets-volume-4"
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
      environment = "prod-us",
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    cpu_idle = false
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "fed-comm-send-announcement-distribution-job" = {
    name                          = "fed-comm-send-announcement-distribution-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/rahul-graphql-communication:production-announcement-distributions-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "secrets-volume-1"
        secret = {
          secret_name = "prod_aws_federation-communication"
          items = [
            {
              path    = "prod_aws_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-2"
        secret = {
          secret_name = "prod_us_federation-communication"
          items = [
            {
              path    = "prod_us_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-3"
        secret = {
          secret_name = "prod_us_federation-communication-cron-announcement-distributions-batch-cron"
          items = [
            {
              path    = "prod_us_federation-communication-cron-announcement-distributions-batch-cron.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-4"
        secret = {
          secret_name = "prod_us_federation-communication-mysql-ro"
          items = [
            {
              path    = "prod_us_federation-communication-mysql-ro.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "secrets-volume-1"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "secrets-volume-2"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "secrets-volume-4"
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
      environment = "prod-us",
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    cpu_idle = false
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "fed-communication-send-announce-notifi-job" = {
    name                          = "fed-communication-send-announce-notifi-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-communication-gar/rahul-graphql-communication:production-announcement-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "secrets-volume-1"
        secret = {
          secret_name = "prod_aws_federation-communication"
          items = [
            {
              path    = "prod_aws_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-2"
        secret = {
          secret_name = "prod_us_federation-communication"
          items = [
            {
              path    = "prod_us_federation-communication.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-3"
        secret = {
          secret_name = "prod_us_federation-communication-cron-announcement-batch-cron"
          items = [
            {
              path    = "prod_us_federation-communication-cron-announcement-batch-cron.json"
              version = "latest"
            }
          ]
        }
      },
      {
        name = "secrets-volume-4"
        secret = {
          secret_name = "prod_us_federation-communication-mysql-ro"
          items = [
            {
              path    = "prod_us_federation-communication-mysql-ro.json"
              version = "latest"
            }
          ]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "secrets-volume-1"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "secrets-volume-2"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "secrets-volume-3"
        mount_path = "/etc/env-secrets.d/secrets3"

      },
      {
        name       = "secrets-volume-4"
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
      environment = "prod-us",
      purpose     = "federation-communication",
      region      = "us-east4"
    }
    cpu_idle = false
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "federation-communication-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"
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
*******************************************/

scheduler_jobs = {
  "federation-comm-create-pending-survey-job" = {
    name                  = "federation-comm-create-pending-survey-scheduler"
    region                = "us-east4"
    target_service_name   = "federation-comm-create-pending-survey-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "federation-comm-expire-pending-survey-resp-job" = {
    name                  = "fed-comm-expire-pending-survey-resp-scheduler"
    region                = "us-east4"
    target_service_name   = "federation-comm-expire-pending-survey-resp-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 */6 * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "fed-comm-send-announcement-distribution-job" = {
    name                  = "fed-comm-send-announcement-distribution-scheduler"
    region                = "us-east4"
    target_service_name   = "fed-comm-send-announcement-distribution-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "fed-communication-send-announce-notifi-job" = {
    name                  = "fed-communication-send-announce-notifi-scheduler"
    region                = "us-east4"
    target_service_name   = "fed-communication-send-announce-notifi-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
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
neg_name = "prod-us-federation-communication-us-east4-neg"

serverless_negs = {
  "prod-us-federation-communication-us-east4-neg" = {
    cloud_run_services = ["federation-communication"]
  },
}


/******************************************
  Details of Internal Load balancer
*******************************************/

int_lb_name = "prod-us-federation-communication-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

managed_certificates = {
  "prod-us-federation-communication-pre-cutover-int-cert" = {
    domain_name              = "communication.prod-us.rahuldev.co"
    description              = "Certificate for the federation-communication internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-federation-communication-int-cert" = {
    domain_name              = "communication.rahul.com"
    description              = "Certificate for the federation-communication internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

default_service_key = "prod-us-federation-communication-us-east4"

backends = {
  "prod-us-federation-communication-us-east4" = {
    serverless_neg_name = "prod-us-federation-communication-us-east4-neg"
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
