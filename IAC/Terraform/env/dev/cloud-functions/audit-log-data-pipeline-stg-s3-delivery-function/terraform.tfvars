service_project_id = "rbn-development"

# ----------------------------------------------------
# IAM ---
# ----------------------------------------------------

service_account_configs = {
  audit-log-data-pipeline-stg-s3-delivery-function = {
    service_account_name = "pipeline-stg-s3-delivery-fun"
    project_level_roles  = ["roles/eventarc.eventReceiver"]
  }
}

bucket_iam_bindings = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectAdmin"
  },
  "bucket_iam_member_02" = {
    bucket = "rahul-audit-log-data-pipeline-staging-bucket",
    role   = "roles/storage.objectAdmin"
  },
}

pubsub_iam_bindings = {
  topic_bindings = {
    "topic-publisher-01" = {
      topic_name = "audit-log-data-pipeline-staging-ingestion-queue"
      role       = "roles/pubsub.publisher"
    }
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
    service_name                     = "audit-log-data-pipeline-stg-s3-delivery-function"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.17.0"
    description                      = "Cloud Run Function (2nd Gen) for audit-log-data-pipeline-stg-s3-delivery-function"
    service_account                  = "pipeline-stg-s3-delivery-fun@rbn-development.iam.gserviceaccount.com"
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
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/audit-log-data-pipeline-stg-s3-delivery-function:v1.0.0"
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
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/audit-log-data-pipeline-staging-s3-delivery-function/audit-log-data-pipeline-staging-s3-delivery-function.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" #"us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

# ----------------------------------------------------
# Pub/Sub ---
# ----------------------------------------------------

pubsub_config = {
  "audit-log-data-pipeline-stg-s3-delivery-function-dlq" = {
    topic_name = "audit-log-data-pipeline-stg-s3-delivery-function-queue-dlq"
    topic_labels = {
      env    = "dev"
      region = "us-east4"
      type   = "dlq"
    }
  }
}

eventarc_triggers = [
  {
    name                    = "audit-log-data-pipeline-stg-s3-delivery-function-trigger-01"
    location                = "us-east4"
    service_account_email   = "pipeline-stg-s3-delivery-fun@rbn-development.iam.gserviceaccount.com"
    destination_run_service = "audit-log-data-pipeline-stg-s3-delivery-function"
    destination_run_region  = "us-east4"
    dynamic_dlq_topic_name  = "audit-log-data-pipeline-stg-s3-delivery-function-queue-dlq"
    destination_run_path    = "/"
    matching_criteria = [
      {
        attribute = "type"
        value     = "google.cloud.audit.log.v1.written"
      },
      {
        attribute = "serviceName"
        value     = "storage.googleapis.com"
      },
      {
        attribute = "methodName"
        value     = "storage.objects.create"
      },
      {
        attribute = "resourceName"
        value     = "projects/_/buckets/rahul-audit-log-data-pipeline-staging-bucket/objects/ready/759501/**"
        operator  = "match-path-pattern"
      }
    ]
  }
]
