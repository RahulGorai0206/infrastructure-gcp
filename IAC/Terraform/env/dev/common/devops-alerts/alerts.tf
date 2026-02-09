resource "google_monitoring_alert_policy" "alert_policy" {
  display_name = "Logging Rate Too High"
  combiner     = "OR"
  conditions {
    display_name = "Logging Rate Too High"
    condition_threshold {
      filter     = "resource.type = \"logging_sink\" AND resource.labels.name != \"_Required\" AND metric.type = \"logging.googleapis.com/exports/byte_count\""
      comparison = "COMPARISON_GT"
      aggregations {
        alignment_period     = "600s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
        group_by_fields = [
          "resource.label.name"
        ]
      }
      duration = "1200s"
      trigger {
        count = 1
      }
      threshold_value = 2621440
    }
  }
  alert_strategy {
    notification_prompts = [
      "OPENED"
    ]
  }
  enabled               = true
  notification_channels = [resource.google_monitoring_notification_channel.devops_alerts.name]
  severity              = "WARNING"
}

