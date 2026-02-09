import {
  id = "projects/rahul-production-us/locations/global/buckets/_Default"
  to = google_logging_project_bucket_config.default
}

resource "google_logging_project_bucket_config" "default" {
  project          = var.project_id
  location         = "global"
  bucket_id        = "_Default"
  enable_analytics = true
  retention_days   = 30
}

module "project_logging" {
  source = "../../../../modules/project-logging"

  project_id        = var.project_id
  audit_bucket_name = var.audit_bucket_name
  ingestion_config  = var.ingestion_config
}

moved {
  from = google_logging_project_exclusion.cloud_run_request_logs_sampling
  to   = module.project_logging.google_logging_project_exclusion.ingestion_sampling
}

resource "google_logging_project_exclusion" "api_app_access_logs" {
  name        = "api-app-access-logs-exclusion"
  project     = var.project_id
  description = "Exclude application-level access logs (FrankenPHP) for api and api-apps"

  filter = "resource.type=\"cloud_run_revision\" AND (resource.labels.service_name=\"api\" OR resource.labels.service_name=\"api-apps\") AND jsonPayload.logger=\"frankenphp\" AND jsonPayload.msg =~ \" - (GET|POST|PUT|DELETE|PATCH|OPTIONS|HEAD) /\""
}

resource "google_logging_project_exclusion" "device_status_noise" {
  name        = "device-status-noise-exclusion"
  project     = var.project_id
  description = "Exclude noisy repetitive logs from device-status"

  filter = "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"device-status\" AND (textPayload =~ \"Access token validation failed\" OR textPayload =~ \"ktdclient connection closed unexpectedly\")"
}