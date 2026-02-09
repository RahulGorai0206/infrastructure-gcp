# host_project_id   = "rahul-management"
service_project_id = "rahul-production-eu"

/******************************************
  Details of Service Accounts
*******************************************/

service_account_configs = {
  federation-custom-resource-policy-enforcer = {
    service_account_name = "federation-custom-rsc-plcy-enf"
  }
}



pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-production-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "custom-resource-prod-eu-policy-event-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_aws_federation-custom-resource-policy-enforcer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "prod_eu_federation-custom-resource-policy-enforcer",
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
  "federation-custom-resource-policy-enforcer" = {
    service_name                  = "federation-custom-rsc-plc-enf"
    datadog_service_name          = "federation-custom-resource-policy-enforcer"
    location                      = "europe-west3"
    create_service_account        = false
    service_account               = "federation-custom-rsc-plcy-enf@rahul-production-eu.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "prod-eu"
      purpose = "federation-custom-resource-policy-enforcer"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = {
        network    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
        subnetwork = "projects/rahul-management/regions/europe-west3/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
      }
    }
    volumes = [
      {
        name = "prod_aws_federation-custom-resource-policy-enforcer"
        secret = {
          secret = "prod_aws_federation-custom-resource-policy-enforcer"
          items = {
            path    = "prod_aws_federation-custom-resource-policy-enforcer.json"
            version = "4"
          }
        }
      },
      {
        name = "prod_eu_federation-custom-resource-policy-enforcer"
        secret = {
          secret = "prod_eu_federation-custom-resource-policy-enforcer"
          items = {
            path    = "prod_eu_federation-custom-resource-policy-enforcer.json"
            version = "8"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:production-policy-enforcer"
        container_name  = "federation-custom-resource-policy-enforcer"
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
            memory = "512Mi"
          }
        }
        volume_mounts = [
          {
            name       = "prod_aws_federation-custom-resource-policy-enforcer"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "prod_eu_federation-custom-resource-policy-enforcer"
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
      max_instance_count = 7
    }
  }
}
