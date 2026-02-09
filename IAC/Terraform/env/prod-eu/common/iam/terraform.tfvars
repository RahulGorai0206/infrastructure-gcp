project_id = "rahul-production-eu"

github_sa_iam = {
  service_account_email = "dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
  iam_roles = [
    "roles/artifactregistry.writer",
    "projects/rahul-production-eu/roles/github_cicd_role",
    "roles/dataflow.developer",
    "roles/iam.serviceAccountUser",
    "roles/storage.objectAdmin",
  ]
}

service_account_configs = {
  prod-eu-gke-sa = {
    service_account_name = "prod-eu-gke-sa"
    project_level_roles  = ["roles/container.defaultNodeServiceAccount", "roles/artifactregistry.reader", "roles/container.developer", "roles/logging.logWriter", "roles/secretmanager.secretAccessor", "roles/iam.serviceAccountUser", "roles/iam.workloadIdentityUser", "roles/managedkafka.client"]
  },
  prod-eu-mgmt-sa = {
    service_account_name = "prod-eu-mgmt-sa"
    project_level_roles  = ["roles/compute.admin", "roles/iam.serviceAccountUser", "roles/artifactregistry.reader", "roles/container.developer", "roles/cloudsql.admin", "roles/redis.admin", "roles/datamigration.admin", "roles/pubsub.viewer", "roles/pubsub.publisher", "roles/pubsub.subscriber", "roles/managedkafka.client"]
  },
  prod-eu-postgre-sa = {
    service_account_name = "prod-eu-postgre-sa"
    project_level_roles  = ["roles/compute.admin", "roles/iam.serviceAccountUser", "roles/compute.networkViewer"]
  },
  prod-eu-debezium-kafka-sa = {
    service_account_name = "prod-eu-debezium-kafka-sa"
    project_level_roles  = ["roles/cloudsql.client", "roles/managedkafka.client", "roles/secretmanager.secretAccessor"]
  },
  prod-eu-cloud-scheduler-sa = {
    service_account_name = "prod-eu-cloud-scheduler-sa"
    project_level_roles  = ["roles/run.invoker", "roles/run.viewer"]
  },
  prod-eu-dataproc-exports-sa = {
    service_account_name    = "prod-eu-dataproc-exports-sa"
    custom_role_id          = "dataproc_exports_role"
    custom_role_permissions = ["storage.objects.create", "storage.objects.update", "storage.objects.delete", "storage.objects.get", "storage.objects.list", "storage.buckets.get"]
    project_level_roles     = ["roles/dataproc.worker", "roles/cloudsql.client", "projects/rahul-production-eu/roles/dataproc_exports_role", "roles/iam.serviceAccountUser", "roles/cloudsql.admin", "roles/secretmanager.secretAccessor", "roles/dataproc.editor", "roles/compute.viewer", "roles/compute.instanceAdmin.v1", "roles/iap.tunnelResourceAccessor"]
  },
  snowflake-storage-role = {
    service_account_name    = "snowflake-storage-role"
    custom_role_id          = "snowflake_storage_role"
    custom_role_permissions = ["storage.objects.list"]
    project_level_roles     = ["projects/rahul-production-eu/roles/snowflake_storage_role"]
  },
  prod-eu-dataflow-sa = {
    service_account_name = "prod-eu-dataflow-sa"
    project_level_roles  = ["roles/storage.admin", "roles/dataflow.worker", "roles/pubsub.subscriber", "roles/artifactregistry.writer", "roles/pubsub.viewer", "roles/viewer", "roles/iam.serviceAccountTokenCreator", "roles/iam.serviceAccountUser", "roles/pubsub.publisher", "roles/dataflow.developer"]
  }
}

# External Snowflake service accounts (not created by Terraform)
external_service_accounts = {
  snowflake-service-account-1 = {
    service_account_email = "k7x800000@sfc-eufrankfurt-1-g4a.iam.gserviceaccount.com"
    project_level_roles = [
      "roles/storage.objectViewer",
      "projects/rahul-production-eu/roles/snowflake_storage_role"
    ]
  }
}
