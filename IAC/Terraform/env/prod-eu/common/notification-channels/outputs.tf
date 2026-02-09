output "notification_channels" {
  description = "The details of the created notification channels."
  value       = google_monitoring_notification_channel.slack
  sensitive   = true
}

