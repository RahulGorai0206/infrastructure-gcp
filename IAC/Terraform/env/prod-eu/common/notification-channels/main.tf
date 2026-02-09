data "google_secret_manager_secret_version" "slack_token" {
  for_each = var.notification_channels
  project  = var.project_id
  secret   = each.value.auth_token_secret_name
  version  = "latest"
}

resource "google_monitoring_notification_channel" "slack" {
  for_each     = var.notification_channels
  project      = var.project_id
  display_name = each.value.display_name
  type         = "slack"
  enabled      = each.value.enabled

  sensitive_labels {
    auth_token = data.google_secret_manager_secret_version.slack_token[each.key].secret_data
  }

  labels = {
    channel_name = each.value.channel_name
  }
}

