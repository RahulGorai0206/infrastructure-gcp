terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/common/cloudflare_a_records_dbs"
  }
}