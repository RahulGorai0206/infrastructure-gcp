/******************************************
	GCS Bucket configuration for Terraform State management
 *****************************************/

terraform {
  backend "gcs" {
    bucket = "rahul-stage-tf-state-us-wst1-01-gcs"
    prefix = "gcp-deployment/terraform/env/stage/regions/us-west1/artifact-registry"
  }
}