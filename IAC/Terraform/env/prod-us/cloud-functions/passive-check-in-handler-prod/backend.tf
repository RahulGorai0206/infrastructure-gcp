terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/cloud-functions/passive-check-in-handler-prod"
  }
}
