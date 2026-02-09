service_project_id               = "rbn-development"
host_project_id                  = "rahul-management"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-graphql-federation-reservation-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "graphql-federation-reservation",
      region      = "us-east4"
    }
  }
}


# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "reservation-events-staging-dlq" = {
    topic_name = "reservation-events-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "reservation-events-staging-dlq-subscription"
        service_account = "graphql-federation-reservation@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
  "notifications-activity-staging" = {
    service_project_id = "rbn-development"
    topic_name         = "notifications-activity-staging"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "notifications-activity-staging-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "notifications-activity-staging-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
        service_account              = "notifications-activity@rbn-development.iam.gserviceaccount.com"
      },
    ]
  },
  "notifications-activity-staging-dlq" = {
    topic_name = "notifications-activity-staging-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name            = "notifications-activity-staging-dlq-subscription"
        service_account = "notifications-activity@rbn-development.iam.gserviceaccount.com"
      }
    ]
  }
}

service_account_configs = {
  graphql-federation-reservation = {
    service_account_name = "graphql-federation-reservation"
    project_level_roles  = ["roles/pubsub.subscriber"]
  }
  update-user-start-time-batch-cron = {
    service_account_name = "update-user-start-batch-cron"
  }
  user-desk-score-batch-cron = {
    service_account_name = "user-desk-score-batch-cron"
  }
  activity-reminder-batch-cron = {
    service_account_name = "activity-reminder-batch-cron"
  }
  external-events-batch-cron = {
    service_account_name = "external-events-batch-cron"
  }
  reservation-user-favorites-batch-cron = {
    service_account_name = "reservation-usr-fav-batch-cron"
  }
  activity-create-batch-cron = {
    service_account_name = "activity-create-batch-cron"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name         = "staging_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_02" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_03" = {
    secret_name         = "staging_graphql-federation-reservation_mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_04" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "graphql-federation-reservation"
  },
  "secret_iam_member_05" = {
    secret_name         = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron",
    role                = "roles/secretmanager.secretAccessor"
    service_account_key = "user-desk-score-batch-cron"
  },
  "secret_iam_member_06" = {
    secret_name         = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron_mysql-rw",
    role                = "roles/secretmanager.secretAccessor"
    service_account_key = "user-desk-score-batch-cron"
  },
  "secret_iam_member_07" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "user-desk-score-batch-cron"
  },
  "secret_iam_member_08" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-time-batch-cron"
  },
  "secret_iam_member_09" = {
    secret_name         = "staging_graphql-federation-reservation_cron_update-user-start-time-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-time-batch-cron"
  },
  "secret_iam_member_10" = {
    secret_name         = "staging_graphql-federation-reservation_cron_update-user-start-time-cron_mysql-rw",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-time-batch-cron"
  },
  "secret_iam_member_11" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "update-user-start-time-batch-cron"
  },
  "secret_iam_member_12" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_13" = {
    secret_name         = "staging_graphql-federation-reservation_cron_activity-reminder-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_14" = {
    secret_name         = "staging_graphql-federation-reservation_mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_15" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-reminder-batch-cron"
  },
  "secret_iam_member_16" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_17" = {
    secret_name         = "staging_graphql-federation-reservation_cron_external-events-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_18" = {
    secret_name         = "staging_graphql-federation-reservation_mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_19" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "external-events-batch-cron"
  },
  "secret_iam_member_20" = {
    secret_name         = "staging_aws_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_21" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_22" = {
    secret_name         = "staging_graphql-federation-reservation_cron_process-user-favorites-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_23" = {
    secret_name         = "staging_graphql-federation-reservation_mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_24" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "reservation-user-favorites-batch-cron"
  },
  "secret_iam_member_25" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_26" = {
    secret_name         = "staging_graphql-federation-reservation_cron_activity-create-batch-cron",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_27" = {
    secret_name         = "staging_graphql-federation-reservation_mysql-ro",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_28" = {
    secret_name         = "staging_datadog_base",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "activity-create-batch-cron"
  },
  "secret_iam_member_29" = {
    secret_name         = "staging_graphql-federation-reservation",
    role                = "roles/secretmanager.secretAccessor",
    service_account_key = "user-desk-score-batch-cron"
  }
}

pubsub_iam_configurations = {
  graphql-federation-reservation = {
    topic_bindings = {
      "topic-publisher-02" = {
        topic_name = "reservation-events-staging-dlq"
        role       = "roles/pubsub.publisher"
      },
      "topic-publisher-03" = {
        topic_name = "notifications-activity-staging"
        role       = "roles/pubsub.publisher"
      },
      "topic-publisher-04" = {
        topic_name = "notifications-activity-staging-dlq"
        role       = "roles/pubsub.publisher"
      },
      "topic-publisher-05" = {
        topic_name = "automatic-desk-booking-service-queue-staging"
        role       = "roles/pubsub.publisher"
      },
      "topic-publisher-06" = {
        topic_name = "dev-google-work-location-google-writer-queue-staging"
        role       = "roles/pubsub.publisher"
      }
    },
    subscription_bindings = {
      "sub-listener-01" = {
        subscription_name = "reservation-events-staging-subscription"
        role              = "roles/pubsub.subscriber"
      },
      "sub-listener-02" = {
        subscription_name = "reservation-events-staging-dlq-subscription"
        role              = "roles/pubsub.subscriber"
      },
      "sub-listener-03" = {
        subscription_name = "notifications-activity-staging-subscription"
        role              = "roles/pubsub.subscriber"
      },
      "sub-listener-04" = {
        subscription_name = "notifications-activity-staging-dlq-subscription"
        role              = "roles/pubsub.subscriber"
      }
    }
  },

  activity_cron = {
    topic_bindings = {
      "topic-publisher-01" = {
        topic_name = "notifications-activity-staging"
        role       = "roles/pubsub.publisher"
      },
      "topic-publisher-02" = {
        topic_name = "notifications-activity-staging-dlq"
        role       = "roles/pubsub.publisher"
      }
    },
    subscription_bindings = {
      "sub-listener-01" = {
        subscription_name = "notifications-activity-staging-subscription"
        role              = "roles/pubsub.subscriber"
      },
      "sub-listener-02" = {
        subscription_name = "notifications-activity-staging-dlq-subscription"
        role              = "roles/pubsub.subscriber"
      }
    }
  },
  user_favorites = {
    subscription_bindings = {
      "sub-listener-01" = {
        subscription_name = "reservation-events-staging-subscription"
        role              = "roles/pubsub.subscriber"
      }
    }
  }
}

cloud_run = {
  "graphql-federation-reservation" = {
    service_name                  = "dev-graphql-federation-reservation-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-federation-reservation"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "graphql-federation-reservation@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "graphql-federation-reservation"
    }
    volumes = [
      {
        name = "staging_aws_graphql-federation-reservation"
        secret = {
          secret = "staging_aws_graphql-federation-reservation"
          items = {
            path    = "staging_aws_graphql-federation-reservation.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret = "staging_graphql-federation-reservation"
          items = {
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }
        }
      },
      {
        name = "staging_graphql-federation-reservation_mysql-ro"
        secret = {
          secret = "staging_graphql-federation-reservation_mysql-ro"
          items = {
            path    = "staging_graphql-federation-reservation_mysql-ro.json"
            version = "9"
          }
        }
      }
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
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging"
        container_name  = "graphql-federation-reservation"
        ports = {
          container_port = 9742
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
            name       = "staging_aws_graphql-federation-reservation"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_graphql-federation-reservation"
            mount_path = "/etc/env-secrets.d/20_secrets"
          },
          {
            name       = "staging_graphql-federation-reservation_mysql-ro"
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
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
  }
}

# ----------------------------------------------------
# Scheduler Jobs ---
# ----------------------------------------------------

scheduler_jobs = {
  "dev-user-desk-score-batch-cron-us-east4" = {
    name                  = "dev-user-desk-score-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-user-desk-score-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 19 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-update-user-start-time-batch-cron-us-east4" = {
    name                  = "dev-update-user-start-time-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-update-user-start-time-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "0 21 * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-activity-reminder-batch-cron-us-east4" = {
    name                  = "dev-activity-reminder-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-activity-reminder-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  },
  "dev-external-events-batch-cron-us-east4" = {
    name                  = "dev-external-events-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-external-events-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/10 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
  "dev-reservation-user-favorites-batch-cron-us-east4" = {
    name                  = "dev-reservation-user-favorites-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-reservation-user-favorites-batch-cron-us-east4-cr-job"
    description           = "Scheduler for Cloud Run Jobs"
    schedule              = "*/1 * * * *"
    http_method           = "POST"
    time_zone             = "America/New_York"
    auth_method           = "OAUTH"
    service_account_email = "dev-cloud-scheduler-sa@rbn-development.iam.gserviceaccount.com"
    oauth_scope           = "https://www.googleapis.com/auth/cloud-platform"
  }
  "dev-activity-create-batch-cron-us-east4" = {
    name                  = "dev-activity-create-batch-cron-us-east4-sched-job"
    region                = "us-east4"
    target_service_name   = "dev-activity-create-batch-cron-us-east4-cr-job"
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
  "dev-user-desk-score-batch-cron-us-east4" = {
    name                          = "dev-user-desk-score-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "graphql-federation-reservation"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-desk-score-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron.json"
            version = "13"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron_mysql-rw"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron_mysql-rw"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron_mysql-rw.json"
            version = "9"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_user-desk-score-batch-cron_mysql-rw"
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
      purpose     = "user-desk-score-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "user-desk-score-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-update-user-start-time-batch-cron-us-east4" = {
    name                          = "dev-update-user-start-time-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-update-user-start-time-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_update-user-start-time-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_update-user-start-time-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_update-user-start-time-cron.json"
            version = "3"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_update-user-start-time-cron_mysql-rw"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_update-user-start-time-cron_mysql-rw"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_update-user-start-time-cron_mysql-rw.json"
            version = "4"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_update-user-start-time-cron"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_update-user-start-time-cron_mysql-rw"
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
    service_account_email = "update-user-start-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "1800s"
    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }

  },
  "dev-activity-reminder-batch-cron-us-east4" = {
    name                          = "dev-activity-reminder-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-activity-reminder-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_activity-reminder-batch-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_activity-reminder-batch-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_activity-reminder-batch-cron.json"
            version = "7"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_mysql-ro"
        secret = {
          secret_name = "staging_graphql-federation-reservation_mysql-ro"
          items = [{
            path    = "staging_graphql-federation-reservation_mysql-ro.json"
            version = "9"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_activity-reminder-batch-cron"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "staging_graphql-federation-reservation_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_secrets"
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
      purpose     = "activity-reminder-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "activity-reminder-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-external-events-batch-cron-us-east4" = {
    name                          = "dev-external-events-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-external-events-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_external-events-batch-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_external-events-batch-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_external-events-batch-cron.json"
            version = "4"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_mysql-ro"
        secret = {
          secret_name = "staging_graphql-federation-reservation_mysql-ro"
          items = [{
            path    = "staging_graphql-federation-reservation_mysql-ro.json"
            version = "9"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_external-events-batch-cron"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "staging_graphql-federation-reservation_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_secrets"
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
      purpose     = "external-events-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "external-events-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  },
  "dev-reservation-user-favorites-batch-cron-us-east4" = {
    name                          = "dev-reservation-user-favorites-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-process-user-favorites-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_aws_graphql-federation-reservation"
        secret = {
          secret_name = "staging_aws_graphql-federation-reservation"
          items = [{
            path    = "staging_aws_graphql-federation-reservation.json"
            version = "1"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_process-user-favorites-batch-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_process-user-favorites-batch-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_process-user-favorites-batch-cron.json"
            version = "6"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_mysql-ro"
        secret = {
          secret_name = "staging_graphql-federation-reservation_mysql-ro"
          items = [{
            path    = "staging_graphql-federation-reservation_mysql-ro.json"
            version = "9"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_aws_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/01_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_process-user-favorites-batch-cron"
        mount_path = "/etc/env-secrets.d/secrets3"
      },
      {
        name       = "staging_graphql-federation-reservation_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_secrets"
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
      purpose     = "reservation-user-favorites-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "reservation-usr-fav-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
  }
  "dev-activity-create-batch-cron-us-east4" = {
    name                          = "dev-activity-create-batch-cron-us-east4-cr-job"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    location                      = "us-east4"
    image                         = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-graphql-federation-reservation-gar/rahul-graphql-reservation:staging-activity-create-batch"
    cloud_run_deletion_protection = true
    volumes = [
      {
        name = "staging_graphql-federation-reservation"
        secret = {
          secret_name = "staging_graphql-federation-reservation"
          items = [{
            path    = "staging_graphql-federation-reservation.json"
            version = "27"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_cron_activity-create-batch-cron"
        secret = {
          secret_name = "staging_graphql-federation-reservation_cron_activity-create-batch-cron"
          items = [{
            path    = "staging_graphql-federation-reservation_cron_activity-create-batch-cron.json"
            version = "6"
          }]
        }
      },
      {
        name = "staging_graphql-federation-reservation_mysql-ro"
        secret = {
          secret_name = "staging_graphql-federation-reservation_mysql-ro"
          items = [{
            path    = "staging_graphql-federation-reservation_mysql-ro.json"
            version = "9"
          }]
        }
      }
    ]
    volume_mounts = [
      {
        name       = "staging_graphql-federation-reservation"
        mount_path = "/etc/env-secrets.d/20_secrets"
      },
      {
        name       = "staging_graphql-federation-reservation_cron_activity-create-batch-cron"
        mount_path = "/etc/env-secrets.d/secrets2"
      },
      {
        name       = "staging_graphql-federation-reservation_mysql-ro"
        mount_path = "/etc/env-secrets.d/30_secrets"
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
      purpose     = "activity-create-batch-cron",
      region      = "us-east4"
    }
    launch_stage = "GA"
    limits = {
      cpu    = "1000m"
      memory = "512Mi"
    }
    max_retries           = 3
    parallelism           = 1
    service_account_email = "activity-create-batch-cron@rbn-development.iam.gserviceaccount.com"
    task_count            = 1
    timeout               = "600s"


    vpc_access = {           # This need to be added only for the services having Internal Load Balancers
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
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
neg-name = "dev-graphql-federation-reservation-us-east4-neg"

serverless_negs = {
  "graphql-federation-reservation-us-east4-neg" = {                         # names might changes as per the naming for the load balancers and cloud run services
    cloud_run_services = ["dev-graphql-federation-reservation-us-east4-cr"] # supply respective cloud run services
  },
}

# ----------------------------------------------------
# Google ext-certs ---
# ----------------------------------------------------
certificate_name = "dev-graphql-federation-reservation-cert"
domain_names = [
  "share.rahuldev.co",
]
location = "global"

network_name      = "dev-main-vpc"
subnet_name       = "dev-vpc-access-pvt-us-east4-subnet"
proxy_subnet_name = "dev-proxy-us-east4-subnet"

labels = {
  environment = "dev"
}
# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------

# prefix               = "dev"
# name                 = "graphql-federation-reservation"
# domain               = "share.rahuldev.co"
# certificate_map_name = "dev-graphql-federation-reservation-cert-map"
# backend_config = {
#   neg_name = "dev-graphql-federation-reservation-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = ["share.rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = ""
#       },
#     ]
#   }
# ]



# ------------------------------------------------------------------
# Ext-Load Balancer configurations
# ------------------------------------------------------------------


prefix               = "dev"
name                 = "graphql-federation-reservation"
certificate_map_name = "dev-graphql-federation-reservation-cert-map"
backend_services = {
  "graphql-federation-reservation" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-graphql-federation-reservation-us-east4-neg"
  },
}
default_backend_key = "graphql-federation-reservation"
routing_rules = [
  {
    hostnames           = ["share.rahuldev.co"]
    default_backend_key = "graphql-federation-reservation"
    path_rules = [
      # {
      #   paths       = ["/"]
      #   backend_key = "graphql-federation-reservation"
      # }
    ]
    path_redirects       = []
    backend_bucket_paths = []
  }
]

secret_manager = {
  secret_manager_001 = {
    id = "staging_graphql-federation-reservation_cron_update-user-start-time-batch-cron"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  },
  secret_manager_002 = {
    id = "staging_graphql-federation-reservation_cron_update-user-start-time-batch-cron_mysql-rw"
    labels = {
      env    = "dev"
      region = "us-east4"
    }
  }
}
