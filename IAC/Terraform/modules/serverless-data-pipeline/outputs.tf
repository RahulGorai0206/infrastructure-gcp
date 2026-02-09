output "bigquery_tables" {
  description = "A map of topic names to the created BigQuery table IDs."
  value       = { for name, table in google_bigquery_table.raw_events : name => table.table_id }
}

output "topic_ids" {
  description = "A map of topic names to the created Pub/Sub topic IDs."
  value       = { for name, mod in module.topic : name => mod.id }
}

output "subscription_paths" {
  description = "A map of topic names to the list of created subscription paths."
  value       = { for name, mod in module.topic : name => mod.subscription_paths }
}

output "dlq_topic_ids" {
  description = "A map of topic names to the created DLQ Pub/Sub topic IDs."
  value       = { for name, mod in module.dlq_topic : name => mod.id }
}