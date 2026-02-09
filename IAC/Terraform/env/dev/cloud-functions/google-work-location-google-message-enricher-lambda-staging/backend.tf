terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/cloud-functions/google-work-location-google-message-enricher-lambda-staging"
  }
}