
/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  repo_01 = {
    repo_name   = "dev-us-east4-hcm-hub-worker-gar"
    region      = "us-east4"
    format      = "DOCKER"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "hcm-hub-worker",
      region      = "us-east4"
    }
  }
}

service_account_configs = {
  hcm-hub-worker = {
    service_account_name = "hcm-hub-worker"
    project_level_roles  = ["roles/pubsub.viewer"]
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_hcm-hub-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_hcm-hub-worker",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base", # For the datadog_service_name
    role        = "roles/secretmanager.secretAccessor"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      # Target the topic defined in the hcm-hub-web config
      topic_name = "hcm-hub-staging"
      role       = "roles/pubsub.publisher"
    }
  },
  subscription_bindings = {
    "sub-listener" = {
      # Target the subscription defined in the hcm-hub-web config
      subscription_name = "hcm-hub-staging"
      role              = "roles/pubsub.subscriber"
    }
  }
}

cloud_run = {
  "hcm-hub-worker" = {
    service_name                  = "dev-hcm-hub-worker-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "hcm-hub-worker"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "hcm-hub-worker@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "hcm-hub-worker"
    }
    vpc_access = {           # This need to be added only for the services with private internal connectivity
      egress = "ALL_TRAFFIC" #  or "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }
    }
    volumes = [
      {
        name = "staging_aws_hcm-hub-worker"
        secret = {
          secret = "staging_aws_hcm-hub-worker"
          items = {
            path    = "staging_aws_hcm-hub-worker.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_hcm-hub-worker"
        secret = {
          secret = "staging_hcm-hub-worker"
          items = {
            path    = "staging_hcm-hub-worker.json"
            version = "12"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-hcm-hub-worker-gar/hcm-hub-worker:1.7.1"
        container_name  = "hcm-hub-worker"
        ports = {
          container_port = 8080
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
            name       = "staging_aws_hcm-hub-worker"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_hcm-hub-worker"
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
            port         = 8080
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
            port         = 8080
            http_headers = []
          }
        }
      }
    ]
    max_instance_request_concurrency = "1"
    scaling = {
      min_instance_count = 1
      max_instance_count = 4
    }
  }
}
# # ------------------------------------------------------------------
# # Serverless Neg configurations
# # ------------------------------------------------------------------

# # project_id = "rbn-develepment"
# region   = "us-east4"
# neg-name = "dev-hcm-hub-worker-us-east4-neg"

# serverless_negs = {
#   "hcm-hub-worker-us-east4" = {                                              # names might changes as per the naming for the load balancers and cloud run services
#     cloud_run_services = ["dev-hcm-hub-worker-us-east4-cr"] # supply respective cloud run services
#   },
# }

# # ----------------------------------------------------
# # Google Manager certs ---
# # ----------------------------------------------------
# host_project_id  = "rahul-management"
# certificate_name = "dev-hcm-hub-worker-cert"
# domain_names = [
#   ".rahuldev.co",
# ]
# location = "global"

# # ------------------------------------------------------------------
# # Load Balancer configurations
# # ------------------------------------------------------------------

# # host_project_id = "rahul_management"
# service_service_project_id = "rbn-development"
# prefix             = "dev"
# name               = "hcm-hub-worker"
# domain             = ".rahuldev.co"
# backend_config = {
#   neg_name = "dev-hcm-hub-worker-us-east4-neg"
#   region   = "us-east4"
# }

# routing_rules = [
#   {
#     hostnames = [".rahuldev.co"] # Replace with actural path and hostnames
#     path_redirects = [
#       {
#         source_paths  = ["/"]
#         redirect_path = "/"
#       },
#     ]
#   }
# ]
