service_project_id = "rbn-development"

/******************************************
  Details of Artifact Repository
 *****************************************/

repo = {
  repo_01 = {
    repo_name   = "atlas-service"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "atlas-service",
      region      = "us-east4"
    }
  }
}

/******************************************
  Details of Service Account
 *****************************************/

service_account_configs = {
  atlas-service = {
    service_account_name = "atlas-service"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_atlas-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_atlas-service",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "atlas-staging-topic-data-topic"
      role       = "roles/pubsub.publisher"
    },
    "topic-publisher-02" = {
      topic_name = "atlas-staging-topic-data-topic-dlq"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "atlas-staging-data-pipeline-subscription"
      role              = "roles/pubsub.subscriber"
    },
    "sub-listener-02" = {
      subscription_name = "atlas-staging-topic-data-topic-dlq-subscription"
      role              = "roles/pubsub.subscriber"
    }
  }
}


bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "gcp-rahul",
    role   = "roles/storage.objectUser"
  },
  "bucket_iam_member_02" = {
    bucket = "gcp-rahul",
    role   = "roles/storage.bucketViewer"
  }
}


/******************************************
  Details of Cloud Run
 *****************************************/

cloud_run = {
  "atlas-service" = {
    service_name                  = "dev-atlas-service-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "atlas-service"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "atlas-service@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"
    service_labels = {
      tier    = "web"
      env     = "dev"
      purpose = "atlas-service"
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
        name = "staging_aws_atlas-service"
        secret = {
          secret = "staging_aws_atlas-service",
          items = {
            path    = "staging_aws_atlas-service.json",
            version = "2"
          }
        }
      },
      {
        name = "staging_atlas-service"
        secret = {
          secret = "staging_atlas-service",
          items = {
            path    = "staging_atlas-service.json",
            version = "48"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/atlas-service/atlas-service:staging-15"
        container_name  = "rahul-atlas-service"
        ports = {
          container_port = 8081
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
          "GCP_PROJECT_ID"         = "rbn-development"
          "ENVIRONMENT_PROVIDER"   = "GCP"
          "DD_SERVICE"             = "rahul-atlas-service"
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
          { name       = "staging_aws_atlas-service",
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          { name       = "staging_atlas-service",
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
            port         = 8081
            http_headers = []
          }
        }
        liveness_probe = {
          initial_delay_seconds = 10
          timeout_seconds       = 120
          period_seconds        = 120
          failure_threshold     = 3
          http_get = {
            path         = "/_healthz"
            port         = 8081
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      # Required due to slow cold start.
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}

/******************************************
  Details Pub-Sub configurations
 *****************************************/

pubsub_config = {
  "atlas-staging-topic-data-topic" = {
    service_project_id = "rbn-development"
    topic_name         = "atlas-staging-topic-data-topic"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
    }
    pull_subscriptions = [
      {
        name                         = "atlas-staging-data-pipeline-subscription"
        ack_deadline_seconds         = 10
        enable_exactly_once_delivery = true
        dead_letter_topic            = "atlas-staging-topic-data-topic-dlq"
        maximum_backoff              = "600s"
        minimum_backoff              = "10s"
      },
    ]
  },
  "atlas-staging-topic-data-topic-dlq" = {
    topic_name = "atlas-staging-topic-data-topic-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
    pull_subscriptions = [
      {
        name = "atlas-staging-topic-data-topic-dlq-subscription" // A subscription to pull failed messages
      }
    ]
  }
}

/******************************************
  Details of Google Managed certs
 *****************************************/

host_project_id  = "rahul-management"
certificate_name = "dev-atlas-service-cert"
domain_names = [
  "atlas.rahuldev.co",
]
location = "global"

/******************************************
  Details of Serverless Neg configurations
 *****************************************/

region   = "us-east4"
neg-name = "dev-atlas-service-us-east4-neg"

serverless_negs = {
  "dev-atlas-service-us-east4-neg" = {
    cloud_run_services = ["dev-atlas-service-us-east4-cr"]
  },
  "dev-atlas-renderer-us-east4-neg" = {
    cloud_run_services = ["dev-atlas-renderer-us-east4-cr"]
  },
}

/******************************************
  Details of Load Balancer configurations
 *****************************************/

prefix               = "dev"
name                 = "atlas-service"
certificate_map_name = "dev-atlas-service-cert-map"
backend_services = {
  "atlas-service" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-atlas-service-us-east4-neg"
  },
  "atlas-renderer" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-atlas-renderer-us-east4-neg"
  },

}
default_backend_key = "atlas-service"
routing_rules = [
  {
    hostnames           = ["atlas.rahuldev.co"]
    default_backend_key = "atlas-service" # This still acts as a final fallback

    # We must use route_rules for all paths on this host because one path has a wildcard.
    # Set path_rules to empty to avoid confusion.
    path_rules = []

    route_rules = [
      # {
      #   priority    = 10 
      #   backend_key = "atlas-service"
      #   match_rules = [
      #     {
      #       prefix_match = "/"
      #     }
      #   ]
      # },
      {
        priority    = 10
        backend_key = "atlas-renderer"
        match_rules = [
          {
            path_template_match = "/*/styles/*/*/*/static-floorplan.png"
          }
        ]
      },
    ]

    path_redirects       = []
    backend_bucket_paths = []
  }
]

/******************************************
  Details of cloud flare configurations
 *****************************************/

cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

/***********************************************
  Details of Google Internal LBs --
************************************************/

int_lb_name = "dev-atlas-service-internal-int-lb"

network_self_link = "projects/rahul-management/global/networks/dev-main-vpc"
subnet_self_link  = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"

labels = {
  environment = "dev"
}

int_managed_certificates = {
  "dev-atlas-internal-pre-cutover-int-cert" = {
    domain_name              = "atlas-internal.rahuldev.co"
    description              = "Certificate for the Atlas-service internal domain"
    create_validation_record = true
    create_dns_record        = true
    zone_id                  = "blank" # <-- Zone ID for rahuldev.co
  },
}

int_default_service_key = "dev-atlas-service-internal-us-east4"

backends = {
  "dev-atlas-service-internal-us-east4" = {
    serverless_neg_name = "dev-atlas-service-us-east4-neg"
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
  },
  "dev-atlas-renderer-internal-us-east4" = {
    serverless_neg_name = "dev-atlas-renderer-us-east4-neg"
    log_config = {
      enable      = false
      sample_rate = 1.0
    }
    route_rules = [
      {
        priority = 20,
        paths    = ["/v*/styles/*/*/*/static-floorplan*.png"]
      }
    ]
  },
}
