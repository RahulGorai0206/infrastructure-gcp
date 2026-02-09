output "notification_id" {
  description = "The ID of the created storage notification."
  value       = google_storage_notification.notification.notification_id
}

output "notification_self_link" {
  description = "The URI of the created notification resource."
  value       = google_storage_notification.notification.self_link
}