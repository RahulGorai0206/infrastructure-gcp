terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/cloud-functions/audit-log-data-pipeline-stg-s3-delivery-function"
  }
}