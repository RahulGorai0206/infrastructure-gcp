terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/cloud-functions/audit-log-data-pipeline-prod-rahul-api-adapter-function"
  }
}
