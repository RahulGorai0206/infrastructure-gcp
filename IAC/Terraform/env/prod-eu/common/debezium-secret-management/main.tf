# -----------------------------------------------------------------------------
# STEP 1: CREATE THE SECRETSTORE
# -----------------------------------------------------------------------------
resource "kubernetes_manifest" "secret_store" {
  manifest = {
    "apiVersion" = "external-secrets.io/v1"
    "kind"       = "SecretStore"
    "metadata" = {
      "name"      = "gcp-secret-store"
      "namespace" = "debezium"
    }
    "spec" = {
      "provider" = {
        "gcpsm" = {
          "projectID" = "rahul-production-eu"
          "auth" = {
            "workloadIdentity" = {
              "clusterLocation"  = "europe-west3"
              "clusterName"      = "prod-eu-west3-cluster-gke"
              "clusterProjectID" = "rahul-production-eu"
              "serviceAccountRef" = {
                "name" = "kafka-connect-sa"
              }
            }
          }
        }
      }
    }
  }
}

# -----------------------------------------------------------------------------
# STEP 2: CREATE THE EXTERNALSECRET
# -----------------------------------------------------------------------------
resource "kubernetes_manifest" "external_secret" {
  depends_on = [kubernetes_manifest.secret_store]

  manifest = {
    "apiVersion" = "external-secrets.io/v1"
    "kind"       = "ExternalSecret"
    "metadata" = {
      "name"      = "debezium-db-credentials"
      "namespace" = "debezium"
    }
    "spec" = {
      "secretStoreRef" = {
        "name" = kubernetes_manifest.secret_store.object.metadata.name
        "kind" = "SecretStore"
      }
      "target" = {
        "name"           = "debezium-db-credentials"
        "creationPolicy" = "Owner"
      }
      "data" = [
        {
          "secretKey" = "DB_USER"
          "remoteRef" = {
            "key"      = "prod_eu_debezium-db"
            "property" = "DB_USER"
          }
        },
        {
          "secretKey" = "DB_PASSWORD"
          "remoteRef" = {
            "key"      = "prod_eu_debezium-db"
            "property" = "DB_PASSWORD"
          }
        }
      ]
    }
  }
}
