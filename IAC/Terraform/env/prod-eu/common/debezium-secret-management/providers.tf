# -----------------------------------------------------------------------------
# TERRAFORM AND PROVIDER CONFIGURATION
# -----------------------------------------------------------------------------

terraform {
  required_version = ">= 1.13.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "7.8.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.38.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.12.0"
    }
  }
}

# -----------------------------------------------------------------------------
# GOOGLE PROVIDER
# -----------------------------------------------------------------------------

provider "google" {}

data "google_client_config" "default" {}

data "google_container_cluster" "default" {
  name     = "prod-eu-west3-cluster-gke"
  location = "europe-west3"
  project  = "rahul-production-eu"
}

# -----------------------------------------------------------------------------
# KUBERNETES PROVIDER
# -----------------------------------------------------------------------------

provider "kubernetes" {
  host  = "https://${data.google_container_cluster.default.control_plane_endpoints_config[0].dns_endpoint_config[0].endpoint}"
  token = data.google_client_config.default.access_token
}

# -----------------------------------------------------------------------------
# HELM PROVIDER
# -----------------------------------------------------------------------------

provider "helm" {
  kubernetes = {
    host  = "https://${data.google_container_cluster.default.control_plane_endpoints_config[0].dns_endpoint_config[0].endpoint}"
    token = data.google_client_config.default.access_token
  }
}
