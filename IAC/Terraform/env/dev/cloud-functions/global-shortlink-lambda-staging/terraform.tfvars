service_project_id = "rbn-development"
binding_sa_key     = "global-shortlink-staging"

service_account_configs = {
  "global-shortlink-staging" = {
    service_account_name = "global-shortlink-staging"
  }
}


bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}


secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_weeklydigest",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run_services = [
  {
    service_name                     = "global-shortlink-staging"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for global-shortlink-staging"
    service_account                  = "global-shortlink-staging@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    invoker_iam_disabled             = true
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
      name  = "global-shortlink-staging-1"
      image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/global-shortlinks-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_globalshortlinks/versions/3"
      }
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
      startup_probe = {
        failure_threshold     = 1
        initial_delay_seconds = 0
        period_seconds        = 240
        timeout_seconds       = 240
        tcp_socket = {
          port = 8080
        }
      }
    }
    build_config = {
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/global-shortlink-lambda-staging/global-shortlink-lambda-staging.zip"
      function_target          = "handler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20"
      enable_automatic_updates = true
    }
  }
]
