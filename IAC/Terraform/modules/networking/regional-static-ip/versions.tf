terraform {
  required_version = ">= 0.13"
  required_providers {

    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
  }

  provider_meta "google" {
    module_name = "blueprints/terraform/terraform-google-address/v4.2.0"
  }

}
