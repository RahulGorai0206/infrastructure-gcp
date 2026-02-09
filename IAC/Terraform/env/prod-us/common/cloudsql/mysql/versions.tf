terraform {
  required_version = ">= 1.6.1"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.1.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.6"
    }
  }
}
