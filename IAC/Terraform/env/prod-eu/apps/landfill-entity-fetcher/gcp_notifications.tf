module "gcs_notification" {
  source   = "../../../../modules/gcs-notification"
  for_each = var.gcs_notifications

  project_id        = var.service_project_id
  bucket_name       = each.value.bucket_name
  payload_format    = each.value.payload_format
  pubsub_topic_name = each.value.pubsub_topic_name
  event_types       = each.value.event_types
  custom_attributes = each.value.custom_attributes
}
