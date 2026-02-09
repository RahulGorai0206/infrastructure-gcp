resource "google_cloud_scheduler_job" "job" {
  for_each = var.scheduler_jobs

  name             = each.value.name
  region           = each.value.region
  project          = var.service_project_id
  description      = each.value.description
  schedule         = each.value.schedule
  time_zone        = each.value.time_zone
  attempt_deadline = each.value.attempt_deadline
  paused           = each.value.paused

  dynamic "retry_config" {
    for_each = each.value.retry_count != null ? [1] : []
    content {
      retry_count = each.value.retry_count
    }
  }

  http_target {
    http_method = each.value.http_method
    uri         = "https://${each.value.region}-run.googleapis.com/v2/projects/${var.service_project_id}/locations/${each.value.region}/jobs/${each.value.target_service_name}:run"
    body        = base64encode(each.value.http_body)

    dynamic "oauth_token" {
      for_each = each.value.auth_method == "OAUTH" ? [1] : []
      content {
        service_account_email = each.value.service_account_email
        scope                 = each.value.oauth_scope
      }
    }

    dynamic "oidc_token" {
      for_each = each.value.auth_method == "OIDC" ? [1] : []
      content {
        service_account_email = each.value.service_account_email
        audience              = each.value.oidc_audience
      }
    }
  }
}
