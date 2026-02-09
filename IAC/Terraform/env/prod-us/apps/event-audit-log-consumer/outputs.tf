output "cloud_run_service_name" {
  value       = module.cloud_run_v2["event-audit-log-consumer"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["event-audit-log-consumer"].email
  description = "Name of the created service account name"
}

output "pubsub_topics" {
  description = "Map of created Pub/Sub topics"
  value = {
    for key, topic in module.pubsub : key => {
      name = topic.topic
      id   = topic.id
    }
  }
}

output "pubsub_subscriptions" {
  description = "Map of created Pub/Sub subscriptions"
  value = {
    for key, topic in module.pubsub : key => {
      pull_subscriptions = topic.subscription_names
    }
  }
}
