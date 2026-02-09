terraform {
  backend "gcs" {
    bucket = "rahul-terraform-state"
    prefix = "rahul-org"
  }
}
