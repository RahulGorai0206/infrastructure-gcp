
# --------------------------------------------------------
# GCS Bucket configuration for Terraform State management
# -------------------------------------------------------- 

terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/regions/us-east4/cloudsql/mysql"
  }
}
