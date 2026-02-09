service_project_id               = "rahul-production-us"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  graphql-federation-reservation = {
    service_account_name = "graphql-fed-reservation-sa"
    project_level_roles  = ["roles/pubsub.subscriber"]
  }
  user-desk-score-batch-cron = {
    service_account_name = "user-desk-score-batch-cron-sa"
  }
  activity-reminder-batch-cron = {
    service_account_name = "activity-reminder-cron-sa"
  }
  external-events-batch-cron = {
    service_account_name = "external-events-batch-cron-sa"
  }
  reservation-user-favorites-batch-cron = {
    service_account_name = "reservation-usr-fav-cron-sa"
    project_level_roles  = ["roles/pubsub.viewer"]
  }
  activity-create-batch-cron = {
    service_account_name = "activity-create-batch-cron-sa"
  }
  update-user-start-batch-cron = {
    service_account_name = "update-user-batch-cron-sa"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_02" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_03" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  }
  "secret_iam_member_04" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  }
  "secret_iam_member_05" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron",
    role                = "roles/secretmanager.secretAccessor"
    service_account_key = "user-desk-score-batch-cron"
  }
  "secret_iam_member_06" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw",
    role                = "roles/secretmanager.secretAccessor"
    service_account_key = "user-desk-score-batch-cron"
  }
  "secret_iam_member_07" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "user-desk-score-batch-cron"
  }
  "secret_iam_member_10" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_11" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  }
  "secret_iam_member_12" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  }
  "secret_iam_member_13" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  }
  "secret_iam_member_14" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_15" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  }
  "secret_iam_member_16" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  }
  "secret_iam_member_17" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  }
  "secret_iam_member_18" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  }
  "secret_iam_member_19" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_20" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  }
  "secret_iam_member_21" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  }
  "secret_iam_member_22" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  }
  "secret_iam_member_23" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_24" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  }
  "secret_iam_member_25" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  }
  "secret_iam_member_26" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_27" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_28" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "user-desk-score-batch-cron"
  },
  "secret_iam_member_29" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_30" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_31" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "user-desk-score-batch-cron"
  },
  "secret_iam_member_32" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_33" = {
    secret_name         = "prod_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-batch-cron"
  },
  "secret_iam_member_34" = {
    secret_name         = "prod_us_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-batch-cron"
  },
  "secret_iam_member_35" = {
    secret_name         = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-batch-cron"
  },
  "secret_iam_member_36" = {
    secret_name         = "prod_us_graphql-federation-reservation-mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-batch-cron"
  },
  "secret_iam_member_37" = {
    secret_name         = "prod_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-batch-cron"
  },
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name          = "reservation-events-production-dlq"
      role                = "roles/pubsub.publisher"
      service_account_key = "graphql-federation-reservation"
    },
    "topic-publisher-02" = {
      topic_name          = "notifications-activity-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "graphql-federation-reservation"
    },
    "topic-publisher-03" = {
      topic_name          = "notifications-activity-production-dlq"
      role                = "roles/pubsub.publisher"
      service_account_key = "graphql-federation-reservation"
    },
    "topic-publisher-04" = {
      topic_name          = "automatic-desk-booking-service-queue-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "graphql-federation-reservation"
    },
    "topic-publisher-05" = {
      topic_name          = "production-google-work-location-google-writer-queue"
      role                = "roles/pubsub.publisher"
      service_account_key = "graphql-federation-reservation"
    },
    "topic-publisher-06" = {
      topic_name          = "reservation-events-production-dlq"
      role                = "roles/pubsub.publisher"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "topic-publisher-07" = {
      topic_name          = "notifications-activity-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "topic-publisher-08" = {
      topic_name          = "notifications-activity-production-dlq"
      role                = "roles/pubsub.publisher"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "topic-publisher-09" = {
      topic_name          = "automatic-desk-booking-service-queue-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "topic-publisher-10" = {
      topic_name          = "production-google-work-location-google-writer-queue"
      role                = "roles/pubsub.publisher"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "topic-publisher-11" = {
      topic_name          = "notifications-activity-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "activity-reminder-batch-cron"
    },
    "topic-publisher-12" = {
      topic_name          = "notifications-activity-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "update-user-start-batch-cron"
    },
    "topic-publisher-13" = {
      topic_name          = "notifications-activity-production"
      role                = "roles/pubsub.publisher"
      service_account_key = "activity-create-batch-cron"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name   = "reservation-events-production-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "graphql-federation-reservation"
    },
    "sub-listener-02" = {
      subscription_name   = "reservation-events-production-dlq-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "graphql-federation-reservation"
    },
    "sub-listener-03" = {
      subscription_name   = "notifications-activity-production-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "graphql-federation-reservation"
    },
    "sub-listener-04" = {
      subscription_name   = "notifications-activity-production-dlq-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "graphql-federation-reservation"
    },
    "sub-listener-05" = {
      subscription_name   = "reservation-events-production-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "sub-listener-06" = {
      subscription_name   = "reservation-events-production-dlq-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "sub-listener-07" = {
      subscription_name   = "notifications-activity-production-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "reservation-user-favorites-batch-cron"
    },
    "sub-listener-08" = {
      subscription_name   = "notifications-activity-production-dlq-subscription"
      role                = "roles/pubsub.subscriber"
      service_account_key = "reservation-user-favorites-batch-cron"
    }
  }
}


/******************************************
  Details of Cloud Run
*******************************************/

cloud_run = {
  "graphql-federation-reservation" = {
    service_name                  = "graphql-federation-reservation"
    datadog_service_name          = "graphql-federation-reservation"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-fed-reservation-sa@rahul-production-us.iam.gserviceaccount.com"
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "prod-us"
      purpose = "graphql-federation-reservation"
    }
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret = "prod_aws_graphql-federation-reservation"
          items = {
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret = "prod_us_graphql-federation-reservation"
          items = {
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-mysql-ro"
        secret = {
          secret = "prod_us_graphql-federation-reservation-mysql-ro"
          items = {
            path    = "prod_us_graphql-federation-reservation-mysql-ro.json"
            version = "latest"
          }
        }
      }
    ]
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:production"
        container_name  = "graphql-federation-reservation"
        ports = {
          container_port = 9742
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "prod_aws_graphql-federation-reservation"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_us_graphql-federation-reservation"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "prod_us_graphql-federation-reservation-mysql-ro"
            mount_path = "/etc/env-secrets.d/30_secrets"
          }
        ]
        resources = {
          cpu_idle          = false
          startup_cpu_boost = true
          limits = {
            cpu    = "1000m"
            memory = "2Gi"
          }
        }
        startup_probe = {
          initial_delay_seconds = 0
          timeout_seconds       = 1
          period_seconds        = 3
          failure_threshold     = 100
          http_get = {
            path         = "/_statusz"
            port         = 9742
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 30
          timeout_seconds       = 2
          period_seconds        = 15
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 9742
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "800"
    scaling = {
      min_instance_count = 2
      max_instance_count = 100 # TODO: Revert to original scaling: 6
    }

  }
}

/******************************************
  Details of Scheduler Jobs
*******************************************/

scheduler_jobs = {
  "user-desk-score-batch-job" = {
    name                  = "user-desk-score-batch-cron-scheduler-job"
    region                = "us-east4"
    target_service_name   = "user-desk-score-batch-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 19 * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "activity-reminder-batch-job" = {
    name                  = "activity-reminder-batch-cron-scheduler-job"
    region                = "us-east4"
    target_service_name   = "activity-reminder-batch-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "external-events-batch-job" = {
    name                  = "external-events-batch-cron-scheduler-job"
    region                = "us-east4"
    target_service_name   = "external-events-batch-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "reservation-user-favorites-batch-job" = {
    name                  = "reservation-user-favorites-batch-cron-scheduler-job"
    region                = "us-east4"
    target_service_name   = "reservation-user-favorites-batch-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/1 * * * *"
    paused                = false
    http_method           = "POST"
    time_zone             = "Etc/UTC"
    auth_method           = "OAUTH"
    service_account_email = "prod-us-cloud-scheduler-sa@rahul-production-us.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "activity-create-batch-job" = {
    name                  = "activity-create-batch-cron-scheduler-job"
    region                = "us-east4"
    target_service_name   = "activity-create-batch-job"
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

/******************************************
  Details of Cloud Run Jobs
*******************************************/

cloud_run_jobs = {
  "user-desk-score-batch-job" = {
    name                          = "user-desk-score-batch-job"
    datadog_service_name          = "graphql-federation-reservation"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/graphql-federation-reservation-user-desk-score-batch-cron@sha256:7129fd5e4824b9d5bed1ae86778e731ae09205a3b357d96f22f5e2d9a88ddc4b"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret_name = "prod_aws_graphql-federation-reservation"
          items = [{
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation"
          items = [{
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-user-desk-score-batch-cron-mysql-rw"
        mount_path = "/etc/env-secrets.d/40_secrets"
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
      purpose     = "user-desk-score-batch-cron",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 1
    parallelism           = 1
    service_account_email = "user-desk-score-batch-cron-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "2700s"


    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "activity-reminder-batch-job" = {
    name                          = "activity-reminder-batch-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:production-activity-reminder-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret_name = "prod_aws_graphql-federation-reservation"
          items = [{
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation"
          items = [{
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-mysql-ro"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-mysql-ro"
          items = [{
            path    = "prod_us_graphql-federation-reservation-mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-activity-reminder-batch-cron"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-mysql-ro"
        mount_path = "/etc/env-secrets.d/40_secrets"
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
      purpose     = "update-user-start-time-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "update-user-batch-cron-sa@rahul-production-us.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "1800s"
    vpc_access = {
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }
    }

  },
  "external-events-batch-job" = {
    name                          = "external-events-batch-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:production-external-events-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret_name = "prod_aws_graphql-federation-reservation"
          items = [{
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation"
          items = [{
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-mysql-ro"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-mysql-ro"
          items = [{
            path    = "prod_us_graphql-federation-reservation-mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-external-events-batch-cron"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-mysql-ro"
        mount_path = "/etc/env-secrets.d/40_secrets"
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
      purpose     = "external-events-batch-cron",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "external-events-batch-cron-sa@rahul-production-us.iam.gserviceaccount.com"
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
  "reservation-user-favorites-batch-job" = {
    name                          = "reservation-user-favorites-batch-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:production-process-user-favorites-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret_name = "prod_aws_graphql-federation-reservation"
          items = [{
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation"
          items = [{
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-mysql-ro"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-mysql-ro"
          items = [{
            path    = "prod_us_graphql-federation-reservation-mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-process-user-favorites-batch-cron"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-mysql-ro"
        mount_path = "/etc/env-secrets.d/40_secrets"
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
      purpose     = "reservation-user-favorites-batch-cron",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "reservation-usr-fav-cron-sa@rahul-production-us.iam.gserviceaccount.com"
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
  "activity-create-batch-job" = {
    name                          = "activity-create-batch-job"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:production-activity-create-batch"
    cloud_run_deletion_protection = false
    volumes = [
      {
        name = "prod_aws_graphql-federation-reservation"
        secret = {
          secret_name = "prod_aws_graphql-federation-reservation"
          items = [{
            path    = "prod_aws_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation"
          items = [{
            path    = "prod_us_graphql-federation-reservation.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron"
          items = [{
            path    = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron.json"
            version = "latest"
          }]
        }
      },
      {
        name = "prod_us_graphql-federation-reservation-mysql-ro"
        secret = {
          secret_name = "prod_us_graphql-federation-reservation-mysql-ro"
          items = [{
            path    = "prod_us_graphql-federation-reservation-mysql-ro.json"
            version = "latest"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "prod_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-cron-activity-create-batch-cron"
        mount_path = "/etc/env-secrets.d/30_secrets"
      },
      {
        name       = "prod_us_graphql-federation-reservation-mysql-ro"
        mount_path = "/etc/env-secrets.d/40_secrets"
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
      purpose     = "activity-create-batch-cron",
      region      = "us-east4"
    }
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "activity-create-batch-cron-sa@rahul-production-us.iam.gserviceaccount.com"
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
  Details of Pub/Sub
*******************************************/

pubsub_config = {
  "reservation-events-production-dlq" = {
    topic_name = "reservation-events-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "reservation-events-production-dlq-subscription"
      }
    ]
  },
  "notifications-activity-production" = {
    service_project_id = "rahul-production-us"
    topic_name         = "notifications-activity-production"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "notifications-activity-production-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "notifications-activity-production-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "notifications-activity-production-dlq" = {
    topic_name = "notifications-activity-production-dlq"
    topic_labels = {
      env    = "prod-us"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "notifications-activity-production-dlq-subscription"
      }
    ]
  }
}

# /********************************************
#   Details of Serverless Neg Configurations
# *********************************************/

region   = "us-east4"
neg_name = "prod-us-graphql-federation-reservation-us-east4-neg"

serverless_negs = {
  "prod-us-graphql-federation-reservation-us-east4-neg" = { # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["graphql-federation-reservation"] # supply respective cloud run services
  },
}

/******************************************
  Load balancer components configs --
*******************************************/

certificate_name = "prod-us-graphql-federation-reservation-cert"
managed_certificates = {
  "prod-us-graphql-federation-reservation-cert-pre-dns-cutover" = {
    domain_name              = "share.prod-us.rahuldev.co"
    description              = "Pre DNS Cutover certificate for Prod-US"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-graphql-federation-reservation-cert" = {
    domain_name              = "share.rahul.com"
    description              = "Production-US certificate"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  },
  "prod-us-graphql-federation-reservation-cert-rahul-app" = {
    domain_name                         = "share.rahul.app"
    description                         = "Production-US certificate for share.rahul.app"
    create_validation_record            = true
    create_cloudflare_validation_record = false
    create_dns_record                   = false
  }
}

address_name            = "prod-us-graphql-federation-reservation-ext-lb-static-ip"
url_map_name            = "prod-us-graphql-federation-reservation-ext-lb"
path_matcher_name       = "prod-us-graphql-federation-reservation-ext-lb-path-matcher"
target_https_proxy_name = "prod-us-graphql-federation-reservation-ext-lb-https-proxy"
forwarding_rule_name    = "prod-us-graphql-federation-reservation-ext-lb-forwarding-rule"

default_service_key = "graphql-federation-reservation"

backend_buckets = {}

backend_services = {
  "graphql-federation-reservation" = {
    service_name = "prod-us-graphql-federation-reservation-ext-lb-backend-service"
    neg_name     = "prod-us-graphql-federation-reservation-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [{
      priority = 100,
      paths = [
        "/reservation/{path=**}",
        "/activity/{path=**}"
      ]
    }]
  }
}

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "prod-us-graphql-federation-reservation-int-lb"

network_self_link = "projects/rahul-management/global/networks/prod-us-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "prod-us"
}

int_managed_certificates = {
  "prod-us-graphql-fed-reservation-pre-cutover-int-cert" = {
    domain_name              = "reservation.prod-us.rahuldev.co"
    description              = "Certificate for the graphql-federation-reservation internal domain (pre-cutover)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-graphql-federation-reservation-int-cert" = {
    domain_name              = "reservation.rahul.com"
    description              = "Certificate for the graphql-federation-reservation internal domain (production)"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahul.com
  }
}

int_default_service_key = "prod-us-graphql-federation-reservation-us-east4"

backends = {
  "prod-us-graphql-federation-reservation-us-east4" = {
    serverless_neg_name = "prod-us-graphql-federation-reservation-us-east4-neg"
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
