module "nightly_calendar_sync" {
  source                   = "../../../../modules/chronos-http-requester"
  project_id               = var.project_id
  region                   = var.region
  vpc_network_self_link    = "projects/rahul-management/global/networks/prod-eu-main-vpc"
  vpc_subnetwork_self_link = "projects/rahul-management/regions/${var.region}/subnetworks/prod-eu-vpc-access-pvt-eu-west3-subnet"
  deletion_protection      = true
  default_secret_name      = "chronos-http-request"

  configs = [
    {
      name        = "eu-calendar-queue-partitioned-sync"
      schedule    = "* * * * *" # Every minute
      time_zone   = "UTC"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/calendars/queue-partitioned-sync"
      method      = "POST"
      max_retries = 1
    },
    {
      name        = "eu-calendar-reconciliation-sync"
      schedule    = "0 0 * * *" # Midnight UTC
      time_zone   = "UTC"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/calendars/queue-partitioned-sync?synced_before_interval=P1D&synced_after_interval=P3M"
      method      = "POST"
      max_retries = 1
    },
    {
      name        = "eu-channel-renewal-microsoft-ews"
      schedule    = "*/20 * * * *" # Every 20 minutes
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/calendars/channels/renew-inactive"
      method      = "POST"
      max_retries = 1
      request_body = jsonencode({
        remote_type = "microsoft_ews"
        threshold   = "PT15M"
      })
    },
    {
      name        = "eu-health-metrics-logging"
      schedule    = "*/5 * * * *" # Every 5 minutes
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/calendars/log-health-metrics"
      method      = "POST"
      max_retries = 1
    },
    {
      name        = "upcoming-event-notifications"
      schedule    = "*/5 * * * *" # Every 5 minutes
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/events/notify-upcoming"
      method      = "POST"
      max_retries = 1
      request_body = jsonencode({
        dry_run = false
        start   = "{LOWER_BOUND}" # Dynamically calculated: now + 5 minutes
        end     = "{UPPER_BOUND}" # Dynamically calculated: now + 10 minutes
      })
      shell_variables = {
        NOW         = "date -u +\"%Y-%m-%dT%H:%M:00Z\""
        LOWER_BOUND = "date -u -d \"@$(($(date -u +%s) + 300))\" +\"%Y-%m-%dT%H:%M:%SZ\""
        UPPER_BOUND = "date -u -d \"@$(($(date -u +%s) + 600))\" +\"%Y-%m-%dT%H:%M:%SZ\""
      }
    },
    {
      name        = "seat-reservation-expander"
      schedule    = "1 1,4 * * *" # At 1:01 AM and 4:01 AM Central European Time
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/reservations/seats/find-and-reexpand-series"
      method      = "POST"
      max_retries = 1
      request_body = jsonencode({
        limit = 100000
      })
    },
    {
      name        = "process-user-requested-deletions"
      schedule    = "0 6 * * *" # At 6:00 AM Central European Time
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/users/remove-requested-deletion"
      method      = "POST"
      max_retries = 1
    },
    {
      name        = "purge-orphaned-booking-window-policies"
      schedule    = "0 2 * * 0" # At 2:00 AM on Sunday Central European Time
      time_zone   = "Europe/Berlin"
      url         = "https://api-internal.prod-eu.rahuldev.co/v1.0/worker/booking-window-policies/purge-orphaned"
      method      = "POST"
      max_retries = 1
    }
  ]
}
