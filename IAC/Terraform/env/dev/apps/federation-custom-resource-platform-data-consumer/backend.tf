terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/apps/federation-custom-resource-platform-data-consumer"
  }
}