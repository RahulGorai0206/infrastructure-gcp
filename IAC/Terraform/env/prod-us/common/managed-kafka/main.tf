# ------------------------------------------------------------------
# Terraform for GCP Managed Kafka Cluster & Topics Creation
# ------------------------------------------------------------------

data "google_compute_subnetwork" "kafka_subnet" {
  project = var.host_project_id
  name    = var.kafka_subnet_name
  region  = var.region
}

data "google_project" "service_project" {
  project_id = var.svc_project_id
}

resource "google_project_iam_member" "kafka_shared_vpc_permission" {
  project = var.host_project_id
  role    = "roles/managedkafka.serviceAgent"
  member  = "serviceAccount:service-${data.google_project.service_project.number}@gcp-sa-managedkafka.iam.gserviceaccount.com"
}

# Create Managed Kafka Cluster and associated Topics
module "managed_kafka" {
  source           = "../../../../modules/managed-kafka"
  project_id       = var.svc_project_id
  region           = var.region
  cluster_id       = var.cluster_id
  subnet_id        = data.google_compute_subnetwork.kafka_subnet.id
  vcpu_count       = var.vcpu_count
  memory_size_gib  = var.memory_size_gib
  kafka_topics     = var.kafka_topics
  rebalance_config = var.rebalance_config

  depends_on = [google_project_iam_member.kafka_shared_vpc_permission]
}
