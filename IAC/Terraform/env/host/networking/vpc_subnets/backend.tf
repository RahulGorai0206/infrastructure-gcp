/******************************************
	GCS Bucket configuration for Terraform State management
 *****************************************/

terraform {
  backend "gcs" {
    bucket = "host-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/host/global/networking/shared_vpc"
  }
}
