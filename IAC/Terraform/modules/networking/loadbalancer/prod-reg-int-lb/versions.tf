terraform {
  required_version = ">= 1.3"
  required_providers {

    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "7.8.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 2.1"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 3.0.0"
    }
  }

  provider_meta "google" {
    module_name = "blueprints/terraform/terraform-google-lb-http:serverless_negs/v13.2.0"
  }

  provider_meta "google-beta" {
    module_name = "blueprints/terraform/terraform-google-lb-http:serverless_negs/v13.2.0"
  }

}

