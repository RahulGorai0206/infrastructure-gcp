service_project_id = "rbn-development"

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  audit-log-data-pipeline-stg-replay-function = {
    service_account_name = "audit-log-replay-stg-sa"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                     = "audit-log-data-pipeline-stg-replay-function"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.17.0"
    description                      = "Cloud Run Function (2nd Gen) for audit-log-data-pipeline-stg-replay-function"
    service_account                  = "audit-log-replay-stg-sa@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    ingress                          = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "worker"
      env    = "dev"
      region = "us-east4"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }]
    }
    container = {
      container_name  = "placeholder-1"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/audit-log-data-pipeline-stg-replay-function:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_audit-log-data-pipeline/versions/4"
        "GCP_SECRET_NAME"  = "projects/rbn-development/secrets/staging_audit-log-data-pipeline/versions/4"
        "NODE_ENV"         = "staging"
      }
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/audit-log-data-pipeline-staging-replay-function/audit-log-data-pipeline-staging-replay-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]
