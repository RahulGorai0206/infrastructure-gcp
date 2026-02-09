terraform {
  backend "gcs" {
    bucket = "dev-tf-state-us-east4-gcs"
    prefix = "gcp-deployment/terraform/env/dev/common/us-east4/datadog-k8s-helm/"
  }
}
