# -----------------------------------------------------------------------------------
# Terraform variables for GCP Monitoring Notification Channels
# -----------------------------------------------------------------------------------

project_id = "rahul-production-eu"

notification_channels = {
  alerts-insights = {
    display_name           = "alerts-insights"
    channel_name           = "#alerts-insights"
    auth_token_secret_name = "internal-gcp-monitoring-slack-auth-token"
    enabled                = true
  },
  info-insights = {
    display_name           = "info-insights"
    channel_name           = "#info-insights"
    auth_token_secret_name = "internal-gcp-monitoring-slack-auth-token"
    enabled                = true
  }
}

