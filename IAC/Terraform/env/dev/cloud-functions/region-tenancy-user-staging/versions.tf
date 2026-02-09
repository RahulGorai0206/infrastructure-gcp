terraform {
  required_version = ">= 1.12.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.6"
    }
    null = {
      source  = "hashicorp/null"
      version = "3.2.4" # Add your version here
    }
    local = {
      source  = "hashicorp/local"
      version = "2.6.1" # Add your version here
    }
  }
}
