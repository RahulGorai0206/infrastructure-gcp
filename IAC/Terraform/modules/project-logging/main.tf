terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.0.0"
    }
  }
}

data "google_bigquery_default_service_account" "bq_sa" {
  project = var.project_id
}

locals {
  # Base filter for Cloud Run request logs (historical/sampling)
  base_filter = "resource.type=\"cloud_run_revision\" AND log_name=~\"/logs/run.googleapis.com%2Frequests$\""

  # Filter for all logs to be archived (Cloud Run, Cloud SQL Slow Logs, Load Balancer)
  archive_filter = <<EOT
resource.type="cloud_run_revision" OR
(resource.type="cloudsql_database" AND log_name=~"/logs/cloudsql.googleapis.com%2Fmysql-slow.log$") OR
resource.type="http_load_balancer"
EOT

  # Services configured for ingestion
  ingestion_services = keys(var.ingestion_config)

  # Clause to match services NOT in the config (exclude 100%)
  not_in_config_clause = length(local.ingestion_services) > 0 ? "NOT resource.labels.service_name=(${join(" OR ", formatlist("\"%s\"", local.ingestion_services))})" : "TRUE"

  # Clauses for specific sampling
  sampling_clauses = [
    for svc, rate in var.ingestion_config :
    "(resource.labels.service_name=\"${svc}\" AND sample(insertId, ${1.0 - rate}))"
  ]

  # Combine clauses
  exclusion_filter_logic = length(local.sampling_clauses) > 0 ? "(${local.not_in_config_clause} OR ${join(" OR ", local.sampling_clauses)})" : "TRUE"

  final_exclusion_filter = "${local.base_filter} AND ${local.exclusion_filter_logic}"
}

# --- GCS Bucket for Audit Logs ---

resource "google_storage_bucket" "audit_logs" {
  name          = var.audit_bucket_name
  location      = var.audit_bucket_location
  force_destroy = var.force_destroy_bucket
  storage_class = "STANDARD"

  uniform_bucket_level_access = true

  # Move to Coldline after 30 days to save costs
  lifecycle_rule {
    condition {
      age = 30
    }
    action {
      type          = "SetStorageClass"
      storage_class = "COLDLINE"
    }
  }

  # Delete after retention period
  lifecycle_rule {
    condition {
      age = var.audit_retention_days
    }
    action {
      type = "Delete"
    }
  }
}

# --- Log Sink to GCS ---
# Sends 100% of archived logs to the bucket

resource "google_logging_project_sink" "audit_sink" {
  name        = "cloud-run-request-logs-gcs-sink"
  project     = var.project_id
  destination = "storage.googleapis.com/${google_storage_bucket.audit_logs.name}"
  filter      = local.archive_filter

  unique_writer_identity = true
}

# Grant Sink Identity permission to write to bucket
resource "google_storage_bucket_iam_member" "sink_writer" {
  bucket = google_storage_bucket.audit_logs.name
  role   = "roles/storage.objectCreator"
  member = google_logging_project_sink.audit_sink.writer_identity
}

# Grant BigQuery Service Agent permission to read from bucket for external tables
resource "google_storage_bucket_iam_member" "bigquery_storage_viewer" {
  bucket = google_storage_bucket.audit_logs.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${data.google_bigquery_default_service_account.bq_sa.email}"
}

# --- Log Exclusion from _Default ---
# Excludes logs based on the sampling config

resource "google_logging_project_exclusion" "ingestion_sampling" {
  name        = "cloud-run-request-logs-sampling"
  project     = var.project_id
  description = "Exclude Cloud Run request logs based on configuration (Default: Exclude All, Opt-in Sampling)"

  filter = local.final_exclusion_filter
}

# --- BigQuery Access ---

resource "google_project_service" "bigquery" {
  project            = var.project_id
  service            = "bigquery.googleapis.com"
  disable_on_destroy = false
}

resource "google_bigquery_dataset" "audit_logs" {
  dataset_id                 = "audit_logs"
  friendly_name              = "Audit Logs"
  description                = "Dataset containing external tables for audit logs stored in GCS"
  location                   = var.audit_bucket_location
  project                    = var.project_id
  delete_contents_on_destroy = false

  depends_on = [google_project_service.bigquery]
}

# --- External Tables (Standard, non-partitioned to ensure stability) ---

resource "google_bigquery_table" "request_logs" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "request_logs"
  project             = var.project_id
  deletion_protection = false

  schema = <<EOF
[
  {"name": "timestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "insertId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "severity", "type": "STRING", "mode": "NULLABLE"},
  {"name": "resource", "type": "JSON", "mode": "NULLABLE"},
  {"name": "httpRequest", "type": "JSON", "mode": "NULLABLE"},
  {"name": "labels", "type": "JSON", "mode": "NULLABLE"},
  {"name": "jsonPayload", "type": "JSON", "mode": "NULLABLE"},
  {"name": "logName", "type": "STRING", "mode": "NULLABLE"},
  {"name": "trace", "type": "STRING", "mode": "NULLABLE"},
  {"name": "spanId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "receiveTimestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "traceSampled", "type": "BOOLEAN", "mode": "NULLABLE"}
]
EOF

  external_data_configuration {
    autodetect            = false
    ignore_unknown_values = true
    source_format         = "NEWLINE_DELIMITED_JSON"
    source_uris           = ["gs://${google_storage_bucket.audit_logs.name}/run.googleapis.com/requests/*"]
  }
}

resource "google_bigquery_table" "stdout_logs" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "stdout_logs"
  project             = var.project_id
  deletion_protection = false

  schema = <<EOF
[
  {"name": "timestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "insertId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "severity", "type": "STRING", "mode": "NULLABLE"},
  {"name": "resource", "type": "JSON", "mode": "NULLABLE"},
  {"name": "labels", "type": "JSON", "mode": "NULLABLE"},
  {"name": "jsonPayload", "type": "JSON", "mode": "NULLABLE"},
  {"name": "textPayload", "type": "STRING", "mode": "NULLABLE"},
  {"name": "logName", "type": "STRING", "mode": "NULLABLE"},
  {"name": "trace", "type": "STRING", "mode": "NULLABLE"},
  {"name": "spanId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "receiveTimestamp", "type": "TIMESTAMP", "mode": "NULLABLE"}
]
EOF

  external_data_configuration {
    autodetect            = false
    ignore_unknown_values = true
    source_format         = "NEWLINE_DELIMITED_JSON"
    source_uris           = ["gs://${google_storage_bucket.audit_logs.name}/run.googleapis.com/stdout/*"]
  }
}

resource "google_bigquery_table" "stderr_logs" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "stderr_logs"
  project             = var.project_id
  deletion_protection = false

  schema = <<EOF
[
  {"name": "timestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "insertId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "severity", "type": "STRING", "mode": "NULLABLE"},
  {"name": "resource", "type": "JSON", "mode": "NULLABLE"},
  {"name": "labels", "type": "JSON", "mode": "NULLABLE"},
  {"name": "jsonPayload", "type": "JSON", "mode": "NULLABLE"},
  {"name": "textPayload", "type": "STRING", "mode": "NULLABLE"},
  {"name": "logName", "type": "STRING", "mode": "NULLABLE"},
  {"name": "trace", "type": "STRING", "mode": "NULLABLE"},
  {"name": "spanId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "receiveTimestamp", "type": "TIMESTAMP", "mode": "NULLABLE"}
]
EOF

  external_data_configuration {
    autodetect            = false
    ignore_unknown_values = true
    source_format         = "NEWLINE_DELIMITED_JSON"
    source_uris           = ["gs://${google_storage_bucket.audit_logs.name}/run.googleapis.com/stderr/*"]
  }
}

resource "google_bigquery_table" "cloudsql_slow_logs" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "cloudsql_slow_logs"
  project             = var.project_id
  deletion_protection = false

  schema = <<EOF
[
  {"name": "timestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "textPayload", "type": "STRING", "mode": "NULLABLE"},
  {"name": "resource", "type": "JSON", "mode": "NULLABLE"},
  {"name": "logName", "type": "STRING", "mode": "NULLABLE"},
  {"name": "insertId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "receiveTimestamp", "type": "TIMESTAMP", "mode": "NULLABLE"}
]
EOF

  external_data_configuration {
    autodetect            = false
    ignore_unknown_values = true
    source_format         = "NEWLINE_DELIMITED_JSON"
    source_uris           = ["gs://${google_storage_bucket.audit_logs.name}/cloudsql.googleapis.com/mysql-slow.log/*"]
  }
}

resource "google_bigquery_table" "load_balancer_logs" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "load_balancer_logs"
  project             = var.project_id
  deletion_protection = false

  schema = <<EOF
[
  {"name": "timestamp", "type": "TIMESTAMP", "mode": "NULLABLE"},
  {"name": "httpRequest", "type": "JSON", "mode": "NULLABLE"},
  {"name": "resource", "type": "JSON", "mode": "NULLABLE"},
  {"name": "severity", "type": "STRING", "mode": "NULLABLE"},
  {"name": "jsonPayload", "type": "JSON", "mode": "NULLABLE"},
  {"name": "logName", "type": "STRING", "mode": "NULLABLE"},
  {"name": "insertId", "type": "STRING", "mode": "NULLABLE"},
  {"name": "receiveTimestamp", "type": "TIMESTAMP", "mode": "NULLABLE"}
]
EOF

  external_data_configuration {
    autodetect            = false
    ignore_unknown_values = true
    source_format         = "NEWLINE_DELIMITED_JSON"
    source_uris           = ["gs://${google_storage_bucket.audit_logs.name}/requests/*"]
  }
}

# --- Simplified Views (Extracting date from filename since hive partitioning is disabled) ---

resource "google_bigquery_table" "requests_view" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "requests_simplified"
  project             = var.project_id
  deletion_protection = false

  view {
    use_legacy_sql = false
    query          = <<EOF
SELECT
  timestamp,
  JSON_VALUE(resource.labels.service_name) as service_name,
  DATE(
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/([0-9]{4})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/([0-9]{2})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/[0-9]{2}/([0-9]{2})/') AS INT64)
  ) AS log_date,
  JSON_VALUE(httpRequest.requestMethod) as request_method,
  JSON_VALUE(httpRequest.requestUrl) as request_url,
  CAST(JSON_VALUE(httpRequest.status) AS INT64) as status,
  JSON_VALUE(httpRequest.latency) as latency,
  JSON_VALUE(httpRequest.userAgent) as user_agent,
  JSON_VALUE(httpRequest.remoteIp) as remote_ip,
  JSON_VALUE(jsonPayload.dd.trace_id) as dd_trace_id,
  JSON_VALUE(jsonPayload.dd.span_id) as dd_span_id,
  jsonPayload,
  insertId
FROM
  `${var.project_id}.${google_bigquery_dataset.audit_logs.dataset_id}.${google_bigquery_table.request_logs.table_id}`
EOF
  }
}

resource "google_bigquery_table" "app_logs_view" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "app_logs_simplified"
  project             = var.project_id
  deletion_protection = false

  view {
    use_legacy_sql = false
    query          = <<EOF
SELECT
  timestamp,
  JSON_VALUE(resource.labels.service_name) as service_name,
  DATE(
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/([0-9]{4})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/([0-9]{2})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/[0-9]{2}/([0-9]{2})/') AS INT64)
  ) AS log_date,
  severity,
  textPayload,
  JSON_VALUE(jsonPayload.dd.trace_id) as dd_trace_id,
  JSON_VALUE(jsonPayload.dd.span_id) as dd_span_id,
  jsonPayload,
  logName as log_name,
  insertId as insert_id
FROM
  `${var.project_id}.${google_bigquery_dataset.audit_logs.dataset_id}.${google_bigquery_table.stdout_logs.table_id}`
UNION ALL
SELECT
  timestamp,
  JSON_VALUE(resource.labels.service_name) as service_name,
  DATE(
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/([0-9]{4})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/([0-9]{2})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/[0-9]{2}/([0-9]{2})/') AS INT64)
  ) AS log_date,
  severity,
  textPayload,
  JSON_VALUE(jsonPayload.dd.trace_id) as dd_trace_id,
  JSON_VALUE(jsonPayload.dd.span_id) as dd_span_id,
  jsonPayload,
  logName as log_name,
  insertId as insert_id
FROM
  `${var.project_id}.${google_bigquery_dataset.audit_logs.dataset_id}.${google_bigquery_table.stderr_logs.table_id}`
EOF
  }
}

resource "google_bigquery_table" "load_balancer_view" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "load_balancer_simplified"
  project             = var.project_id
  deletion_protection = false

  view {
    use_legacy_sql = false
    query          = <<EOF
SELECT
  timestamp,
  DATE(
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/([0-9]{4})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/([0-9]{2})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/[0-9]{2}/([0-9]{2})/') AS INT64)
  ) AS log_date,
  httpRequest as http_request,
  severity,
  jsonPayload,
  logName as log_name,
  insertId as insert_id
FROM
  `${var.project_id}.${google_bigquery_dataset.audit_logs.dataset_id}.${google_bigquery_table.load_balancer_logs.table_id}`
EOF
  }
}

resource "google_bigquery_table" "slow_queries_view" {
  dataset_id          = google_bigquery_dataset.audit_logs.dataset_id
  table_id            = "slow_queries_simplified"
  project             = var.project_id
  deletion_protection = false

  view {
    use_legacy_sql = false
    query          = <<EOF
SELECT
  timestamp,
  DATE(
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/([0-9]{4})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/([0-9]{2})/') AS INT64),
    CAST(REGEXP_EXTRACT(_FILE_NAME, r'/[0-9]{4}/[0-9]{2}/([0-9]{2})/') AS INT64)
  ) AS log_date,
  textPayload as query_details,
  JSON_VALUE(resource.labels.database_id) as database_id,
  insertId as insert_id
FROM
  `${var.project_id}.${google_bigquery_dataset.audit_logs.dataset_id}.${google_bigquery_table.cloudsql_slow_logs.table_id}`
EOF
  }
}