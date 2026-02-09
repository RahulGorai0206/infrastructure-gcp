resource "google_managed_kafka_connect_cluster" "mkc_cluster" {
  provider           = google-beta
  count              = var.configure_kafka_connectors ? 1 : 0
  project            = var.project_id
  connect_cluster_id = "kafka-connect-cluster"
  kafka_cluster      = google_managed_kafka_cluster.kafka_cluster.id
  location           = var.region
  capacity_config {
    vcpu_count   = var.vcpu_count
    memory_bytes = var.memory_size_gib * 1024 * 1024 * 1024
  }
  gcp_config {
    access_config {
      network_configs {
        primary_subnet   = "projects/${var.project_id}/regions/us-east4/subnetworks/default"
        dns_domain_names = ["${google_managed_kafka_cluster.kafka_cluster.cluster_id}.us-east4.managedkafka.${var.project_id}.cloud.goog"]
      }
    }
  }
}

resource "google_managed_kafka_connector" "managed_kafka_connectors" {
  provider        = google-beta
  count           = var.configure_kafka_connectors ? 1 : 0
  project         = var.project_id
  connector_id    = "kafka-pub-sub-connector-01"
  connect_cluster = google_managed_kafka_connect_cluster.mkc_cluster[0].connect_cluster_id
  location        = var.region
  configs = {
    "connector.class"  = "com.google.pubsub.kafka.source.CloudPubSubSourceConnector"
    "name"             = "kafka-pub-sub-connector-01"
    "tasks.max"        = "1"
    "kafka.topic"      = "GMK_TOPIC_ID"
    "cps.subscription" = "CPS_SUBSCRIPTION_ID"
    "cps.project"      = var.project_id
    "value.converter"  = "org.apache.kafka.connect.converters.ByteArrayConverter"
    "key.converter"    = "org.apache.kafka.connect.storage.StringConverter"
  }
}