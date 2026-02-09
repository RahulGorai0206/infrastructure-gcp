terraform {
  required_version = ">= 1.6.1"
  required_providers {
    null = {
      source  = "hashicorp/null"
      version = "~> 3.1"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "7.8.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.6"
    }
  }

  provider_meta "google" {
    module_name = "blueprints/terraform/terraform-google-sql-db:postgresql/v20.2.0"
  }
  provider_meta "google-beta" {
    module_name = "blueprints/terraform/terraform-google-sql-db:postgresql/v20.2.0"
  }

}
