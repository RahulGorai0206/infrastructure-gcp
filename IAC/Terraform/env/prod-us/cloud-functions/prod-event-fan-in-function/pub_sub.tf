module "pubsub" {
  source = "../../../../modules/pub-sub"

  project_id = var.service_project_id

  for_each                         = var.pubsub_config
  topic                            = each.value.topic_name
  create_topic                     = try(each.value.create_topic, true)
  topic_labels                     = each.value.topic_labels
  subscription_labels              = each.value.subscription_labels
  pull_subscriptions               = each.value.pull_subscriptions
  push_subscriptions               = each.value.push_subscriptions
  cloud_storage_subscriptions      = each.value.cloud_storage_subscriptions
  schema                           = each.value.schema
  topic_message_retention_duration = each.value.topic_message_retention_duration
}
