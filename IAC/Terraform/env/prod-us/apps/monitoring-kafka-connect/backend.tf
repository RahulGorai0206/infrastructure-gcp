terraform {
  backend "gcs" {
    bucket = "prod-us-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/prod-us/apps/monitoring-kafka-connect"
  }
} # This was kept to ensure the entire backend got deleted. Can remove after the resource removal is complete.

