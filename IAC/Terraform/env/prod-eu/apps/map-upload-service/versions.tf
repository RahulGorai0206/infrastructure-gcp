terraform {
  required_version = ">= 1.12.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.6"
    }
  }
}
