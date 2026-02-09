# terraform.tfvars for the prod-us/common/logging environment
# These values are specific to the production us environment.

project_id = "rahul-production-us"
region     = "us-east4"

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