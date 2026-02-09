project_id = "rbn-development"

service_account_gke = {
  service_account = "dev-gke-sa"
}

service_account_mgmt = {
  service_account = "dev-mgmt-sa"
}

service_account_postgre = {
  service_account = "dev-postgre-sa"
}

service_account_configs = {
  dev-github-oauth-sa = {
    service_account_name = "dev-github-oauth-sa"
    project_level_roles  = ["roles/artifactregistry.writer", "projects/rbn-development/roles/github_cicd_role", "roles/dataflow.developer", "roles/iam.serviceAccountUser", "roles/storage.objectAdmin"]
  },
  dev-debezium-kafka-sa = {
    service_account_name = "dev-debezium-kafka-sa"
    project_level_roles  = ["roles/cloudsql.client", "roles/managedkafka.client", "roles/secretmanager.secretAccessor"]
  },
  dev-cloud-scheduler-sa = {
    service_account_name = "dev-cloud-scheduler-sa"
    project_level_roles  = ["roles/run.invoker", "roles/run.viewer"]
  },
  dev-dataflow-sa = {
    service_account_name = "dev-dataflow-sa"
    project_level_roles  = ["roles/storage.objectAdmin", "roles/dataflow.worker", "roles/pubsub.subscriber", "roles/artifactregistry.writer", "roles/pubsub.viewer", "roles/iam.serviceAccountTokenCreator", "roles/iam.serviceAccountUser", "roles/pubsub.publisher", "roles/dataflow.developer"]
  },
  dev-dataproc-exports-sa = {
    service_account_name    = "dev-dataproc-exports-sa"
    custom_role_id          = "dataproc_exports_role"
    custom_role_permissions = ["storage.objects.create", "storage.objects.update", "storage.objects.delete", "storage.objects.get", "storage.objects.list", "storage.buckets.get"]
    project_level_roles = ["roles/dataproc.worker", "roles/cloudsql.client", "projects/rbn-development/roles/dataproc_exports_role",
    "roles/iam.serviceAccountUser", "roles/cloudsql.admin", "roles/secretmanager.secretAccessor", "roles/dataproc.editor", "roles/compute.viewer", "roles/compute.instanceAdmin.v1", "roles/iap.tunnelResourceAccessor"]
  },
  snowflake-storage-role = {
    service_account_name    = "snowflake-storage-role"
    custom_role_id          = "snowflake_storage_role"
    custom_role_permissions = ["storage.objects.list"]
    project_level_roles     = ["projects/rbn-development/roles/snowflake_storage_role"]
  }
}

# External Snowflake service accounts (not created by Terraform)
external_service_accounts = {
  snowflake-service-account-1 = {
    service_account_email = "cyunrwahhh@va3-22da.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/storage.objectViewer",
      "projects/rbn-development/roles/snowflake_storage_role"
    ]
  },
  snowflake-service-account-2 = {
    service_account_email = "uxfcmfgitk@va3-22da.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/storage.objectViewer",
      "projects/rbn-development/roles/snowflake_storage_role"
    ]
  },
  prod-us-cloudbuild-sa = {
    service_account_email = "205542412214@cloudbuild.gserviceaccount.com"
    project_level_roles = [
      "roles/artifactregistry.writer"
    ]
  },
  prod-us-cloudbuild-service-agent = {
    service_account_email = "service-205542412214@gcp-sa-cloudbuild.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/artifactregistry.writer"
    ]
  },
  prod-us-compute-default-sa = {
    service_account_email = "205542412214-compute@developer.gserviceaccount.com"
    project_level_roles = [
      "roles/artifactregistry.writer"
    ]
  },
  prod-us-dataflow-sa = {
    service_account_email = "prod-us-dataflow-sa@rahul-production-us.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/artifactregistry.writer"
    ]
  }
}
