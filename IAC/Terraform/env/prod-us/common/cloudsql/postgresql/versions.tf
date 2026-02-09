terraform {
  required_version = ">= 1.6.1"
  required_providers {
    google = {
      source  = "hashicorp/google"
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
