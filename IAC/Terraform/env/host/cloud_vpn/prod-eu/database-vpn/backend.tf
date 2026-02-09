terraform {
  backend "gcs" {
    bucket = "host-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/host/cloud_vpn/prod-eu/database-vpn"
  }
}