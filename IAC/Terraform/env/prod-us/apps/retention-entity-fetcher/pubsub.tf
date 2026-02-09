module "pubsub" {
  source   = "../../../../modules/pub-sub"
  for_each = var.pubsub_config

  project_id                       = coalesce(each.value.service_project_id, var.service_project_id)
  topic                            = each.value.topic_name
  topic_labels                     = each.value.topic_labels
  subscription_labels              = each.value.subscription_labels
  pull_subscriptions               = each.value.pull_subscriptions
  push_subscriptions               = each.value.push_subscriptions
  cloud_storage_subscriptions      = lookup(each.value, "cloud_storage_subscriptions", [])
  schema                           = lookup(each.value, "schema", null)
  topic_message_retention_duration = lookup(each.value, "topic_message_retention_duration", null)
}
