module "pubsub" {
  source = "../../../../modules/pub-sub"

  project_id   = var.service_project_id
  for_each     = var.pubsub_config
  topic        = each.value.topic_name
  topic_labels = each.value.topic_labels
}