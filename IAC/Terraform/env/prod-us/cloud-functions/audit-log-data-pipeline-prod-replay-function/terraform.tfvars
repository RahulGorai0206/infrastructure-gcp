service_project_id = "rahul-production-us"

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  audit-log-data-pipeline-prod-replay-function = {
    service_account_name = "audit-log-replay-prod-sa"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "prod-us-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_audit-log-data-pipeline",
    role        = "roles/secretmanager.secretAccessor"
  }
}

# ----------------------------------------------------
# Cloud Function ---
# ----------------------------------------------------

cloud_run_services = [
  {
    service_name                  = "audit-log-data-pipeline-prod-replay-function"
    location                      = "us-east4"
    node_version                  = "20.17.0"
    description                   = "Cloud Run Function (2nd Gen) for audit-log-data-pipeline-prod-replay-function"
    service_account               = "audit-log-replay-prod-sa@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    ingress                       = "INGRESS_TRAFFIC_INTERNAL_ONLY"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
    service_labels = {
      tier   = "worker"
      env    = "prod-us"
      region = "us-east4"
    }
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
      }]
    }
    container = {
      container_name  = "placeholder-1"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/audit-log-data-pipeline-prod-replay-function:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_audit-log-data-pipeline/versions/latest"
        "GCP_SECRET_NAME"  = "projects/rahul-production-us/secrets/prod_us_audit-log-data-pipeline/versions/latest"
        "NODE_ENV"         = "production"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://production-us-cloud-function-source-us-east4-gcs/prod-zips/audit-log-data-pipeline-production-replay-function/audit-log-data-pipeline-production-replay-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]
