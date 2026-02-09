# terraform.tfvars for the dev/common/logging environment
# These values are specific to the development environment.

project_id        = "rbn-development"
region            = "us-east4"
audit_bucket_name = "rahul-development-request-logs-archive"

ingestion_config = {
  "api"                            = 0.01
  "rooms-service"                  = 0.01
  "api-apps"                       = 0.01
  "platform-pipeline-proxy"        = 0.01
  "scheduler-service"              = 0.01
  "device-status"                  = 0.01
  "api-internal"                   = 0.01
  "graphql-hive-router"            = 0.01
  "automatic-desk-booking-service" = 0.01
  "atlas-service"                  = 0.01
}