module "eventarc_trigger" {
  source = "../../../../modules/eventarc"

  for_each = { for trigger in var.eventarc_triggers : trigger.name => trigger }

  project_id              = var.service_project_id
  location                = each.value.location
  trigger_name            = each.value.name
  labels                  = each.value.labels
  service_account_email   = each.value.service_account_email
  destination_run_service = each.value.destination_run_service
  destination_run_region  = each.value.destination_run_region
  destination_run_path    = each.value.destination_run_path
  event_filter_type       = try(each.value.event_filter_type, null)
  matching_criteria       = try(each.value.matching_criteria, [])
  pubsub_topic            = try(each.value.pubsub_topic_name, null) != null ? "projects/${var.service_project_id}/topics/${each.value.pubsub_topic_name}" : null
  depends_on              = [module.pubsub, module.service_accounts, module.cloud_run_v2_service]
}
