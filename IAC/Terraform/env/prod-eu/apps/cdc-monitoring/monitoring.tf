# ABOUTME: Creates log-based metric and alert policy for ALERT:* log statements in cdc-monitoring
# ABOUTME: Monitors Cloud Run job logs and alerts when ALERT:* patterns are detected

resource "google_logging_metric" "alert_log_metric" {
  name        = "cdc-monitoring-alert-logs"
  filter      = "resource.type=\"cloud_run_job\" AND resource.labels.job_name=\"cdc-monitoring\" AND resource.labels.location=\"europe-west3\" AND (textPayload=~\"ALERT:.*\" OR jsonPayload.message=~\"ALERT:.*\" OR jsonPayload.textPayload=~\"ALERT:.*\")"
  description = "Counts log entries containing ALERT:* from cdc-monitoring Cloud Run job"

  metric_descriptor {
    metric_kind = "DELTA"
    value_type  = "INT64"
  }
}

resource "google_monitoring_alert_policy" "alert_log_policy" {
  display_name = "CDC Monitoring - ALERT:* Log Detection in rahul-production-eu"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "ALERT:* log statements detected"

    condition_threshold {
      # While duplicate, the resource type filter is required for this module.
      filter          = "metric.type=\"logging.googleapis.com/user/${google_logging_metric.alert_log_metric.name}\" AND resource.type=\"cloud_run_job\""
      duration        = "0s"
      comparison      = "COMPARISON_GT"
      threshold_value = 0

      aggregations {
        alignment_period   = "900s" # 15 minute alignment period, since the job runs every 10 minutes. Includes 5 minutes of buffer.
        per_series_aligner = "ALIGN_RATE"
      }
    }
  }

  notification_channels = ["projects/rahul-production-eu/notificationChannels/17836308298533273716"] # alerts-insights
  project               = var.service_project_id
  documentation {
    mime_type = "text/markdown"
    content   = <<EOT
    View this alert in the GCP console to see which tables triggered the alert.

    This means that the CDC pipeline may be lagging behind the source database - all according to the configured alert thresholds in the cdc-monitoring Cloud Run job.

    Refer to the [CDC Runbook](https://rahul.atlassian.net/wiki/spaces/LEX/pages/4720590871/CDC+Pipeline+Runbook) to debug further.
    EOT
  }
}

