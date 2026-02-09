# host_project_id   = "rahul-management"


/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"


service_account_configs = {
  federation-custom-resource-platform-data-consumer = {
    service_account_name = "fed-custom-rsc-plat-data-con"
  }
}

# pubsub_iam_bindings = {
#   subscription_bindings = {
#     "sub-listener-01" = {
#       subscription_name = "custom-resource-staging-platform-event-queue"
#       role              = "roles/pubsub.subscriber"
#     }
#   }
# }

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-custom-resource-pdc",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-custom-resource-pdc",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource-platform-data-consumer" = {
    service_name                  = "dev-fed-custom-res-plat-data-consumer-us-east4-cr"
    datadog_service_name          = "federation-custom-resource-platform-data-consumer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "fed-custom-rsc-plat-data-con@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "federation-custom-resource-platform-data-consumer"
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
        name = "staging_aws_federation-custom-resource-pdc"
        secret = {
          secret = "staging_aws_federation-custom-resource-pdc"
          items = {
            path    = "staging_aws_federation-custom-resource-pdc.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-custom-resource-pdc"
        secret = {
          secret = "staging_federation-custom-resource-pdc"
          items = {
            path    = "staging_federation-custom-resource-pdc.json"
            version = "17"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource-platform-data-consumer:5.0.0"
        container_name  = "federation-custom-resource-platform-data-consumer"
        ports = {
          container_port = 9747
          name           = "http1"
        }
        env_vars = {
          "ENV_SECRETS_CONFIG_DIR" = "/etc/env-secrets.d"
        }
        volume_mounts = [
          {
            name       = "staging_aws_federation-custom-resource-pdc"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-custom-resource-pdc"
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
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
