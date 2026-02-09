terraform {
  required_version = ">= 1.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = "rahulcompliance"
  region  = "us-central1"

  default_labels = {
    environment = "rahul-org"
    managed_by  = "terraform"
  }
}
