terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/cloud-functions/google-work-location-google-message-enricher-lambda-prod"
  }
}
