terraform {
  backend "gcs" {
    bucket = "host-tf-state-us-east4-gcs" # add tfstate bucket name here
    prefix = "gcp-deployment/terraform/env/host/global/cloud_vpn/prod-eu/database-vpn"
  }
}