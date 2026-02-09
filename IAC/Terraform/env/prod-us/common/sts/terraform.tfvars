project_id  = "rahul-production-us"
s3_role_arn = "arn:aws:iam::290444451957:role/TransferS3AccessRoleProduction"

buckets_config = {
  rahul-assistant-frontend = {
    source_s3_bucket = "rahul-assistant-frontend",
    dest_gcs_bucket  = "gcp-rahul-assistant-frontend-prod-us"
  },
  rahul-assistant-service = {
    source_s3_bucket = "rahul-assistant-service",
    dest_gcs_bucket  = "gcp-rahul-assistant-service-prod-us"
  },
  rahul-extensions = {
    source_s3_bucket        = "rahul-extensions",
    dest_gcs_bucket         = "gcp-rahul-extensions-prod-us"
    bucket_exclusion_prefix = "staging/"
  },
  rahul-rooms = {
    source_s3_bucket = "rahul-rooms",
    dest_gcs_bucket  = "gcp-rahul-rooms-prod-us"
  },
  rahul-status-board = {
    source_s3_bucket = "rahul-status-board",
    dest_gcs_bucket  = "gcp-rahul-status-board-prod-us"
  },
  amplify-rahulcompass-production-124144-deployment = {
    source_s3_bucket = "amplify-rahulcompass-production-124144-deployment",
    dest_gcs_bucket  = "gcp-amplify-rahulcompass-production-124144-deployment"
  },
  amplitude-rahul = {
    source_s3_bucket = "amplitude-rahul",
    dest_gcs_bucket  = "gcp-amplitude-rahul"
  },
  "aws-glue-scripts-290444451957-us-east-1" = {
    source_s3_bucket = "aws-glue-scripts-290444451957-us-east-1",
    dest_gcs_bucket  = "gcp-glue-scripts-us-east4"
  },
  "badge-presence-collector-us-east-1-production" = {
    source_s3_bucket = "badge-presence-collector-us-east-1-production",
    dest_gcs_bucket  = "gcp-badge-presence-collector-us-east4-production"
  },
  "boards.rahul.com" = {
    source_s3_bucket = "boards.rahul.com",
    dest_gcs_bucket  = "gcp-boards-rahul-com"
  },
  "ci-rbndev-com-state-store" = {
    source_s3_bucket = "ci-rbndev-com-state-store",
    dest_gcs_bucket  = "gcp-ci-rbndev-com-state-store"
  },
  "data.rahul.com" = {
    source_s3_bucket = "data.rahul.com",
    dest_gcs_bucket  = "gcp-data-rahul-com"
  },
  "docs.rahul.com" = {
    source_s3_bucket = "docs.rahul.com",
    dest_gcs_bucket  = "gcp-docs-rahul-com"
  },
  "google-integration-lambda-bucket-production" = {
    source_s3_bucket = "google-integration-lambda-bucket-production",
    dest_gcs_bucket  = "gcp-integration-lambda-bucket-production"
  },
  "health-checkpoints-production" = {
    source_s3_bucket = "health-checkpoints-production",
    dest_gcs_bucket  = "gcp-health-checkpoints-production"
  },
  "hybrid-index" = {
    source_s3_bucket = "hybrid-index",
    dest_gcs_bucket  = "gcp-hybrid-index"
  },
  "landfill-entity-fetcher-results-bucket-production-us-east-1" = {
    source_s3_bucket = "landfill-entity-fetcher-results-bucket-production-us-east-1",
    dest_gcs_bucket  = "gcp-landfill-entity-fetcher-results-bucket-production-us-east4"
  },
  "prod-insights-rds-exports" = {
    source_s3_bucket = "prod-insights-rds-exports",
    dest_gcs_bucket  = "gcp-prod-insights-rds-exports"
  },
  "production-rahul-data-lake" = {
    source_s3_bucket = "production-rahul-data-lake",
    dest_gcs_bucket  = "gcp-production-rahul-data-lake"
  },
  "production-workplace-dashboard" = {
    source_s3_bucket = "production-workplace-dashboard",
    dest_gcs_bucket  = "gcp-production-workplace-dashboard"
  },
  "redshift-migration-production-bucket" = {
    source_s3_bucket = "redshift-migration-production-bucket",
    dest_gcs_bucket  = "gcp-redshift-migration-production-bucket"
  },
  "retention-entity-fetcher-results-bucket-production-us-east-1" = {
    source_s3_bucket = "retention-entity-fetcher-results-bucket-production-us-east-1",
    dest_gcs_bucket  = "gcp-retention-entity-fetcher-results-bucket-production-us-east4"
  },
  "rahul-api-access-logs-production" = {
    source_s3_bucket = "rahul-api-access-logs-production",
    dest_gcs_bucket  = "gcp-rahul-api-access-logs-production"
  },
  "rahul-arrival-display-production" = {
    source_s3_bucket = "rahul-arrival-display-production",
    dest_gcs_bucket  = "gcp-rahul-arrival-display-production"
  },
  rahul-atlas = {
    source_s3_bucket = "rahul-atlas",
    dest_gcs_bucket  = "gcp-rahul-atlas"
  },
  "rahul-audit-log-data-pipeline-production-bucket" = {
    source_s3_bucket = "rahul-audit-log-data-pipeline-production-bucket",
    dest_gcs_bucket  = "gcp-rahul-audit-log-data-pipeline-production-bucket"
  },
  "rahul-campus-app-us-east-1-production" = {
    source_s3_bucket = "rahul-campus-app-us-east-1-production",
    dest_gcs_bucket  = "gcp-rahul-campus-app-us-east4-production"
  },
  "rahul-compass" = {
    source_s3_bucket = "rahul-compass",
    dest_gcs_bucket  = "gcp-rahul-compass"
  },
  "rahul-dashboard" = {
    source_s3_bucket = "rahul-dashboard",
    dest_gcs_bucket  = "gcp-rahul-dashboard"
  },
  "rahul-entities-production" = {
    source_s3_bucket = "rahul-entities-production",
    dest_gcs_bucket  = "gcp-rahul-entities-production"
  },
  "rahul-exports-production" = {
    source_s3_bucket = "rahul-exports-production",
    dest_gcs_bucket  = "gcp-rahul-exports-production"
  },
  "rahul-exports-productionshadow" = {
    source_s3_bucket = "rahul-exports-productionshadow",
    dest_gcs_bucket  = "gcp-rahul-exports-productionshadow"
  },
  "rahul-gainsight-redshift-production" = {
    source_s3_bucket = "rahul-gainsight-redshift-production",
    dest_gcs_bucket  = "gcp-rahul-gainsight-redshift-production"
  },
  "rahul-guest-ui-production" = {
    source_s3_bucket = "rahul-guest-ui-production",
    dest_gcs_bucket  = "gcp-rahul-guest-ui-production"
  },
  "rahul-insights-data-ingestion-production-snowflake" = {
    source_s3_bucket = "rahul-insights-data-ingestion-production-snowflake",
    dest_gcs_bucket  = "gcp-rahul-insights-data-ingestion-production-snowflake"
  },
  "rahul-insights-data-ingestion-productionshadow-snowflake" = {
    source_s3_bucket = "rahul-insights-data-ingestion-productionshadow-snowflake",
    dest_gcs_bucket  = "gcp-rahul-insights-data-ingestion-productionshadow-snowflake"
  },
  "rahul-insights-ui-production" = {
    source_s3_bucket = "rahul-insights-ui-production",
    dest_gcs_bucket  = "gcp-rahul-insights-ui-production"
  },
  rahul-ios = {
    source_s3_bucket = "rahul-ios",
    dest_gcs_bucket  = "gcp-rahul-ios"
  },
  "rahul-jenkins-ci-artifacts" = {
    source_s3_bucket = "rahul-jenkins-ci-artifacts",
    dest_gcs_bucket  = "gcp-rahul-jenkins-ci-artifacts"
  },
  "rahul-rooms-device-dashboard-internal" = {
    source_s3_bucket = "rahul-rooms-device-dashboard-internal",
    dest_gcs_bucket  = "gcp-rahul-rooms-device-dashboard-internal"
  },
  "rahul-schedule-ui-production" = {
    source_s3_bucket = "rahul-schedule-ui-production",
    dest_gcs_bucket  = "gcp-rahul-schedule-ui-production"
  },
  "rahul-scim-user-request-production-env" = {
    source_s3_bucket = "rahul-scim-user-request-production-env",
    dest_gcs_bucket  = "gcp-rahul-scim-user-request-production-env"
  },
  "rahul-setup-ui-production" = {
    source_s3_bucket = "rahul-setup-ui-production",
    dest_gcs_bucket  = "gcp-rahul-setup-ui-production"
  },
  "rahul-terraform-state-production" = {
    source_s3_bucket = "rahul-terraform-state-production",
    dest_gcs_bucket  = "gcp-rahul-terraform-state-production"
  },
  "rahul-tickets-us-east-1-production" = {
    source_s3_bucket = "rahul-tickets-us-east-1-production",
    dest_gcs_bucket  = "gcp-rahul-tickets-us-east4-production"
  },
  "rahul-visits-ui-production" = {
    source_s3_bucket = "rahul-visits-ui-production",
    dest_gcs_bucket  = "gcp-rahul-visits-ui-us-east4-production"
  },
  "rahulplatform.com" = {
    source_s3_bucket = "rahulplatform.com",
    dest_gcs_bucket  = "gcp-rahulplatform-com"
  },
  "rahul-api-docs" = {
    source_s3_bucket = "rahul-api-docs",
    dest_gcs_bucket  = "gcp-rahul-api-docs"
  },
  "rahul-images" = {
    source_s3_bucket = "rahul",
    dest_gcs_bucket  = "gcp-rahul-images-us-east4"
  }
}
