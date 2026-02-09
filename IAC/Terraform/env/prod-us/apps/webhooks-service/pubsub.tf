module "pubsub" {
  source = "../../../../modules/pub-sub"

  project_id = var.service_project_id

  for_each            = var.pubsub_config
  topic               = each.value.topic_name
  topic_labels        = each.value.topic_labels
  subscription_labels = each.value.subscription_labels
  pull_subscriptions  = each.value.pull_subscriptions
  push_subscriptions  = each.value.push_subscriptions
}
