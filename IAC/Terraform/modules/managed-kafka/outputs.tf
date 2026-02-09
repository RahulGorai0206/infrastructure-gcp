output "cluster_name" {
  description = "The name of the GCP Managed Kafka cluster"
  value       = google_managed_kafka_cluster.kafka_cluster.name
}