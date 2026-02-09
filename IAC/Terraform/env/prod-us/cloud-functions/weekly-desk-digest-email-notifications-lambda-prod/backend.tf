terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/cloud-functions/weekly-desk-digest-email-notifications-lambda-prod"
  }
}
