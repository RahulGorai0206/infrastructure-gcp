locals {
  # Map configuration keys to their corresponding Service Account emails
  activity_cron_sa_config_map = {
    activity_cron = [
      module.service_accounts.activity-create-batch-cron.email,
      module.service_accounts.activity-reminder-batch-cron.email
    ]
  }

  # activity-cron Pub/Sub Topic IAM Bindings Variable
  activity_cron_topic_iam_bindings = flatten([
    for config_key, sa_emails in local.activity_cron_sa_config_map : [
      for email in sa_emails : [
        for key, binding in var.pubsub_iam_configurations[config_key].topic_bindings : {
          id     = "${config_key}-${key}-${email}" # Must include email for uniqueness
          topic  = binding.topic_name
          role   = binding.role
          member = "serviceAccount:${email}"
        }
      ]
    ]
  ])

  # activity-cron Pub/Sub Subscriptions IAM Bindings Variable
  activity_cron_subscription_iam_bindings = flatten([
    for config_key, sa_emails in local.activity_cron_sa_config_map : [
      for email in sa_emails : [
        for key, binding in var.pubsub_iam_configurations[config_key].subscription_bindings : {
          id           = "${config_key}-${key}-${email}"
          subscription = binding.subscription_name
          role         = binding.role
          member       = "serviceAccount:${email}"
        }
      ]
    ]
  ])
}
