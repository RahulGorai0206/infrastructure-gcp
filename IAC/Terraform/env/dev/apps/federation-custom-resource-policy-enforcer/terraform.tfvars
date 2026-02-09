# host_project_id   = "rahul-management"


/******************************************
  Details of Artifact Repository
 *****************************************/

service_project_id = "rbn-development"

repo = {
  federation-custom-resource-policy-enforcer = {
    repo_name   = "dev-us-east4-federation-custom-resource-policy-enforcer-gar"
    region      = "us-east4"
    description = "For Docker Images"
    labels = {
      environment = "dev",
      purpose     = "federation-custom-resource-policy-enforcer",
      region      = "us-east4"
    }
  }
}
service_account_configs = {
  federation-custom-resource-policy-enforcer = {
    service_account_name = "federation-custom-rsc-plcy-enf"
  }
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "custom-resource-staging-event-bus"
      role       = "roles/pubsub.publisher"
    }
  }
  subscription_bindings = {
    "sub-listener-01" = {
      subscription_name = "custom-resource-staging-policy-event-queue"
      role              = "roles/pubsub.subscriber"
    }
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_aws_federation-custom-resource-policy-enforcer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_02" = {
    secret_name = "staging_federation-custom-resource-policy-enforcer",
    role        = "roles/secretmanager.secretAccessor"
  },
  "secret_iam_member_03" = {
    secret_name = "staging_datadog_base",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run = {
  "federation-custom-resource-policy-enforcer" = {
    service_name                  = "dev-federation-custom-rsc-plc-enf-us-east4-cr"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    datadog_service_name          = "federation-custom-resource-policy-enforcer"
    location                      = "us-east4"
    create_service_account        = false
    service_account               = "federation-custom-rsc-plcy-enf@rbn-development.iam.gserviceaccount.com"
    cloud_run_deletion_protection = true
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    service_labels = {
      tier    = "worker"
      env     = "dev"
      purpose = "federation-custom-resource-policy-enforcer"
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
        name = "staging_aws_federation-custom-resource-policy-enforcer"
        secret = {
          secret = "staging_aws_federation-custom-resource-policy-enforcer"
          items = {
            path    = "staging_aws_federation-custom-resource-policy-enforcer.json"
            version = "1"
          }
        }
      },
      {
        name = "staging_federation-custom-resource-policy-enforcer"
        secret = {
          secret = "staging_federation-custom-resource-policy-enforcer"
          items = {
            path    = "staging_federation-custom-resource-policy-enforcer.json"
            version = "19"
          }
        }
      }
    ]
    containers = [
      {
        container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-federation-custom-resource-gar/federation-custom-resource:staging-policy-enforcer"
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
            name       = "staging_aws_federation-custom-resource-policy-enforcer"
            mount_path = "/etc/env-secrets.d/01_secrets"
          },
          {
            name       = "staging_federation-custom-resource-policy-enforcer"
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
      min_instance_count = 1
      max_instance_count = 5
    }
  }
}
