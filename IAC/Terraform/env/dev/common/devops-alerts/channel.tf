data "google_secret_manager_secret_version" "slack_token" {
  secret  = "internal-gcp-monitoring-slack-auth-token"
  version = "latest"
}


resource "google_monitoring_notification_channel" "devops_alerts" {
  display_name = "devops_alerts Slack Channel"
  type         = "slack"
  labels = {
    "channel_name" = "#devops_alerts"
  }
  sensitive_labels {
    auth_token = data.google_secret_manager_secret_version.slack_token.secret_data
  }
}
