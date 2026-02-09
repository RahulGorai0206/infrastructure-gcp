# -----------------------------------------------------------------------------
# VARIABLES
# -----------------------------------------------------------------------------

variable "gcp_project_id" {
  description = "The GCP Project ID where the GKE cluster and SA reside."
  default     = "rahul-production-eu"
}

# -----------------------------------------------------------------------------
# STEP 1: CREATE DEBEZIUM NAMESPACE
# -----------------------------------------------------------------------------

resource "kubernetes_namespace" "debezium" {
  metadata {
    name = "debezium"
  }
}

# -----------------------------------------------------------------------------
# STEP 2: INSTALL EXTERNAL SECRETS OPERATOR VIA HELM (WITH CRDs)
# -----------------------------------------------------------------------------

resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  repository       = "https://charts.external-secrets.io"
  chart            = "external-secrets"
  namespace        = "external-secrets"
  create_namespace = true

  # Ensures CRDs are installed
  set = [
    {
      name  = "installCRDs"
      value = "true"
    }
  ]
  timeout         = 600
  wait            = true
  cleanup_on_fail = true
}

# -----------------------------------------------------------------------------
# STEP 3: CREATE KUBERNETES SERVICE ACCOUNT (KSA)
# -----------------------------------------------------------------------------

resource "kubernetes_service_account" "kafka_connect_sa" {
  metadata {
    name      = "kafka-connect-sa"
    namespace = kubernetes_namespace.debezium.metadata[0].name
    annotations = {
      "iam.gke.io/gcp-service-account" = "prod-eu-debezium-kafka-sa@rahul-production-eu.iam.gserviceaccount.com"
    }
  }
  depends_on = [kubernetes_namespace.debezium]
}

# -----------------------------------------------------------------------------
# STEP 4: BIND IAM POLICY FOR WORKLOAD IDENTITY
# -----------------------------------------------------------------------------
# Define the data source to fetch GCP Project Number from Provided GCP Project ID
data "google_project" "gcp_prod_eu_project" {
  project_id = var.gcp_project_id
}

resource "google_service_account_iam_member" "workload_identity_user" {
  service_account_id = "projects/${var.gcp_project_id}/serviceAccounts/prod-eu-debezium-kafka-sa@rahul-production-eu.iam.gserviceaccount.com"
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.gcp_project_id}.svc.id.goog[${kubernetes_namespace.debezium.metadata[0].name}/${kubernetes_service_account.kafka_connect_sa.metadata[0].name}]"
}

resource "google_project_iam_member" "artifact_registry_reader" {
  project = "rbn-development" # It pulls artifact images from Dev GAR.
  role    = "roles/artifactregistry.reader"
  member  = "principal://iam.googleapis.com/projects/${data.google_project.gcp_prod_eu_project.number}/locations/global/workloadIdentityPools/${var.gcp_project_id}.svc.id.goog/subject/ns/${kubernetes_namespace.debezium.metadata[0].name}/sa/${kubernetes_service_account.kafka_connect_sa.metadata[0].name}"
}
