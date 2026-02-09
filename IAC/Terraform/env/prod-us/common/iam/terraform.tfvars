project_id = "rahul-production-us"

github_sa_iam = {
  service_account_email = "dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
  iam_roles = [
    "roles/artifactregistry.writer",
    "projects/rahul-production-us/roles/github_cicd_role",
    "roles/dataflow.developer",
    "roles/iam.serviceAccountUser",
    "roles/storage.objectAdmin",
  ]
}

service_account_configs = {
  prod-us-gke-sa = {
    service_account_name = "prod-us-gke-sa"
    project_level_roles  = ["roles/container.defaultNodeServiceAccount", "roles/artifactregistry.reader", "roles/container.developer", "roles/logging.logWriter", "roles/secretmanager.secretAccessor", "roles/iam.serviceAccountUser", "roles/iam.workloadIdentityUser", "roles/managedkafka.client"]
  },
  prod-us-mgmt-sa = {
    service_account_name = "prod-us-mgmt-sa"
    project_level_roles  = ["roles/compute.admin", "roles/iam.serviceAccountUser", "roles/artifactregistry.reader", "roles/container.developer", "roles/cloudsql.admin", "roles/redis.admin", "roles/datamigration.admin", "roles/pubsub.viewer", "roles/pubsub.publisher", "roles/pubsub.subscriber", "roles/managedkafka.client"]
  },
  prod-us-postgre-sa = {
    service_account_name = "prod-us-postgre-sa"
    project_level_roles  = ["roles/compute.admin", "roles/iam.serviceAccountUser", "roles/compute.networkViewer"]
  },
  prod-us-debezium-kafka-sa = {
    service_account_name = "prod-us-debezium-kafka-sa"
    project_level_roles  = ["roles/cloudsql.client", "roles/managedkafka.client", "roles/secretmanager.secretAccessor"]
  },
  prod-us-cloud-scheduler-sa = {
    service_account_name = "prod-us-cloud-scheduler-sa"
    project_level_roles  = ["roles/run.invoker", "roles/run.viewer"]
  },
  snowflake-storage-role = {
    service_account_name    = "snowflake-storage-role"
    custom_role_id          = "snowflake_storage_role"
    custom_role_permissions = ["storage.objects.list"]
    project_level_roles     = ["projects/rahul-production-us/roles/snowflake_storage_role"]
  },
  prod-us-dataproc-exports-sa = {
    service_account_name    = "prod-us-dataproc-exports-sa"
    custom_role_id          = "dataproc_exports_role"
    custom_role_permissions = ["storage.objects.create", "storage.objects.update", "storage.objects.delete", "storage.objects.get", "storage.objects.list", "storage.buckets.get"]
    project_level_roles     = ["roles/dataproc.worker", "roles/cloudsql.client", "projects/rahul-production-us/roles/dataproc_exports_role", "roles/iam.serviceAccountUser", "roles/cloudsql.admin", "roles/secretmanager.secretAccessor", "roles/dataproc.editor", "roles/compute.viewer", "roles/compute.instanceAdmin.v1", "roles/iap.tunnelResourceAccessor"]
  },
  prod-us-dataflow-sa = {
    service_account_name = "prod-us-dataflow-sa"
    project_level_roles  = ["roles/storage.admin", "roles/dataflow.worker", "roles/pubsub.subscriber", "roles/pubsub.viewer", "roles/viewer", "roles/iam.serviceAccountTokenCreator", "roles/iam.serviceAccountUser", "roles/pubsub.publisher", "roles/dataflow.developer"]
  }
}

# External Snowflake service accounts (not created by Terraform)
external_service_accounts = {
  snowflake-service-account-1 = {
    service_account_email = "obyqtewewn@va3-22da.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/storage.objectViewer",
      "projects/rahul-production-us/roles/snowflake_storage_role"
    ]
  }
}
