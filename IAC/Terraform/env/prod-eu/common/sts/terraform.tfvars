project_id  = "rahul-production-eu"
s3_role_arn = "arn:aws:iam::148807789605:role/TransferS3AccessRoleProduction"

buckets_config = {
  "badge-presence-collector-eu-central-1-production" = {
    source_s3_bucket = "badge-presence-collector-eu-central-1-production",
    dest_gcs_bucket  = "gcp-badge-presence-collector-eu-west3-production"
  },
  "dashboard-bucket-production" = {
    source_s3_bucket = "dashboard-bucket-production",
    dest_gcs_bucket  = "gcp-dashboard-bucket-production-eu"
  },
  "google-integration-lambda-bucket-production-eu" = {
    source_s3_bucket = "google-integration-lambda-bucket-production-eu",
    dest_gcs_bucket  = "gcp-integration-lambda-bucket-production-eu-west3"
  },
  "health-checkpoints-production-eu" = {
    source_s3_bucket = "health-checkpoints-production-eu",
    dest_gcs_bucket  = "gcp-health-checkpoints-production-eu-west3"
  },
  "landfill-entity-fetcher-results-bucket-production-eu-central-1" = {
    source_s3_bucket = "landfill-entity-fetcher-results-bucket-production-eu-central-1",
    dest_gcs_bucket  = "gcp-landfill-entity-fetcher-results-bucket-production-eu-west3"
  },
  "prod-de-insights-rds-exports" = {
    source_s3_bucket = "prod-de-insights-rds-exports",
    dest_gcs_bucket  = "gcp-prod-de-insights-rds-exports"
  },
  "production-eu-central-1-rahul-data-lake" = {
    source_s3_bucket = "production-eu-central-1-rahul-data-lake",
    dest_gcs_bucket  = "gcp-production-eu-west3-rahul-data-lake"
  },
  "production-workplace-dashboard-eu" = {
    source_s3_bucket = "production-workplace-dashboard-eu",
    dest_gcs_bucket  = "gcp-production-workplace-dashboard-eu"
  },
  "rahul-arrival-display-production-eu" = {
    source_s3_bucket = "rahul-arrival-display-production-eu",
    dest_gcs_bucket  = "gcp-rahul-arrival-display-production-eu"
  },
  "rahul-atlas-eu1" = {
    source_s3_bucket = "rahul-atlas-eu1",
    dest_gcs_bucket  = "gcp-rahul-atlas-eu-west3"
  },
  "rahul-dashboard-production" = {
    source_s3_bucket = "rahul-dashboard-production",
    dest_gcs_bucket  = "gcp-rahul-dashboard-production-eu"
  },
  "rahul-exports-production-de" = {
    source_s3_bucket = "rahul-exports-production-de",
    dest_gcs_bucket  = "gcp-rahul-exports-production-de"
  },
  "rahul-floorplans-eu1" = {
    source_s3_bucket = "rahul-floorplans-eu1",
    dest_gcs_bucket  = "gcp-rahul-floorplans-eu-west3"
  },
  "rahul-guest-ui-production-eu-central-1" = {
    source_s3_bucket = "rahul-guest-ui-production-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-guest-ui-production-eu-west3"
  },
  "rahul-hybrid-index" = {
    source_s3_bucket = "rahul-hybrid-index",
    dest_gcs_bucket  = "gcp-rahul-hybrid-index-production-eu"
  },
  "rahul-images-eu1" = {
    source_s3_bucket = "rahul-images-eu1",
    dest_gcs_bucket  = "gcp-rahul-images-eu-west3"
  },
  "rahul-insights-data-ingestion-de-production-snowflake" = {
    source_s3_bucket = "rahul-insights-data-ingestion-de-production-snowflake",
    dest_gcs_bucket  = "gcp-rahul-insights-data-ingestion-de-production-snowflake"
  },
  "rahul-insights-ui-production-eu-central-1" = {
    source_s3_bucket = "rahul-insights-ui-production-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-insights-ui-production-eu-west3"
  },
  "rahul-schedule-ui-production-eu-central-1" = {
    source_s3_bucket = "rahul-schedule-ui-production-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-schedule-ui-production-eu-west3"
  },
  "rahul-scim-user-request-prod-eu" = {
    source_s3_bucket = "rahul-scim-user-request-prod-eu",
    dest_gcs_bucket  = "gcp-rahul-scim-user-request-prod-eu"
  },
  "rahul-setup-ui-production-eu-central-1" = {
    source_s3_bucket = "rahul-setup-ui-production-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-setup-ui-production-eu-west3"
  },
  "rahul-status-board-production-eu-central-1" = {
    source_s3_bucket = "rahul-status-board-production-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-status-board-production-eu-west3"
  },
  "rahul-tickets-eu-central-1-production" = {
    source_s3_bucket = "rahul-tickets-eu-central-1-production",
    dest_gcs_bucket  = "gcp-rahul-tickets-eu-west3-production"
  },
  "rahul-visits-ui-eu-central-1-production" = {
    source_s3_bucket = "rahul-visits-ui-eu-central-1-production",
    dest_gcs_bucket  = "gcp-rahul-visits-ui-eu-west3-production"
  },
  "rahul-otel-lambda-config-production-de-eu-central-1" = {
    source_s3_bucket = "rahul-otel-lambda-config-production-de-eu-central-1",
    dest_gcs_bucket  = "gcp-rahul-otel-lambda-config-production-de-eu-west3"
  }
}
