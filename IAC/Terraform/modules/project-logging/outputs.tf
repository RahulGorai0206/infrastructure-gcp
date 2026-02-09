output "audit_bucket_name" {
  description = "The name of the GCS bucket storing audit logs."
  value       = google_storage_bucket.audit_logs.name
}

output "sink_writer_identity" {
  description = "The service account identity used by the log sink."
  value       = google_logging_project_sink.audit_sink.writer_identity
}

output "bigquery_dataset_id" {
  description = "The BigQuery dataset ID for audit logs."
  value       = google_bigquery_dataset.audit_logs.dataset_id
}

output "bigquery_table_id" {
  description = "The BigQuery external table ID for request logs."
  value       = google_bigquery_table.request_logs.table_id
}