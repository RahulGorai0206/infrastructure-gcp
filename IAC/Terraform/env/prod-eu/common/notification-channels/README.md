# Notification Channels

This module creates notification channels for GCP Monitoring.

## Variables

- `project_id`: The GCP project ID where notification channels will be created.
- `notification_channels`: A map of notification channel configurations.

## To add a new notification channel:

1. Add the channel name to the `notification_channels` map in `terraform.tfvars`.

{
    display_name           = "Alerts Insights"
    channel_name           = "#alerts-insights"
    auth_token_secret_name = "internal-gcp-monitoring-slack-auth-token"
    enabled                = true
}

- display_name: The display name of the notification channel - this just shows up in the GCP console.
- channel_name: The name of the channel to send notifications to. This is the channel name in Slack.
- auth_token_secret_name: The name of the secret in Secret Manager that contains the Slack webhook token. This will be the same for all notification channels, in all envs.
- enabled: Whether the notification channel is enabled.

2. Merge your pull request.

3. Refer to the notification channel name by notification URL  - for example: `projects/rahul-production-eu/notificationChannels/12755636259990879852` - which comes after getting the notification URL from the GCP console - "Slack" -> Link icon https://console.cloud.google.com/monitoring/alerting/notifications?project=rahul-production-eu. See IAC/Terraform/env/prod-eu/apps/cdc-monitoring/monitoring.tf for an example.

