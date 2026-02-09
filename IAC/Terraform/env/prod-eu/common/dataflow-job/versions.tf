terraform {
  required_version = ">= 1.6.1"
  required_providers {
    google = {
      source  = "hashicorp/google-beta"
      version = "7.8.0"
    }
  }
}
