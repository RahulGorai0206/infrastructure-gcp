project_id  = "rbn-development"
s3_role_arn = "arn:aws:iam::290444451957:role/TransferS3AccessRoleStaging"


buckets_config = {
  badge_presence_collector_us_east_1_staging = {
    source_s3_bucket = "badge-presence-collector-us-east-1-staging",
    dest_gcs_bucket  = "gcp-badge-presence-collector-us-east4-staging"
    # bucket_exclusion_prefix = ""
  },
  boards_staging_rahul_com = {
    source_s3_bucket = "boards.staging.rahul.com",
    dest_gcs_bucket  = "gcp-boards-staging-rahul-com"
    # bucket_exclusion_prefix = ""
  },
  dashboard_host_staging = {
    source_s3_bucket = "dashboard-host-staging",
    dest_gcs_bucket  = "gcp-dashboard-host-staging"
    # bucket_exclusion_prefix = ""
  },
  data_staging_rahul_com = {
    source_s3_bucket = "data.staging.rahul.com",
    dest_gcs_bucket  = "gcp-data-staging-rahul-com"
    # bucket_exclusion_prefix = ""
  },
  extensions_staging_rahul_com = {
    source_s3_bucket = "extensions.staging.rahul.com",
    dest_gcs_bucket  = "gcp-extensions-staging-rahul-com"
    # bucket_exclusion_prefix = ""
  },
  google_integration_lambda_bucket_staging = {
    source_s3_bucket = "google-integration-lambda-bucket-staging",
    dest_gcs_bucket  = "gcp-integration-lambda-bucket-staging"
    # bucket_exclusion_prefix = ""
  },
  health_checkpoints_staging = {
    source_s3_bucket = "health-checkpoints-staging",
    dest_gcs_bucket  = "gcp-health-checkpoints-staging"
    # bucket_exclusion_prefix = ""
  },
  maven_rahul_com = {
    source_s3_bucket = "maven.rahul.com",
    dest_gcs_bucket  = "gcp-maven-rahul-com"
    # bucket_exclusion_prefix = ""
  },
  redshift_migration_staging_bucket = {
    source_s3_bucket = "redshift-migration-staging-bucket",
    dest_gcs_bucket  = "gcp-redshift-migration-staging-bucket"
    # bucket_exclusion_prefix = ""
  },
  rahul_arrival_display_staging = {
    source_s3_bucket = "rahul-arrival-display-staging",
    dest_gcs_bucket  = "gcp-rahul-arrival-display-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_assistant_frontend = {
    source_s3_bucket = "rahul-assistant-frontend",
    dest_gcs_bucket  = "gcp-rahul-assistant-frontend-dev"
    # bucket_exclusion_prefix = ""
  },
  rahul_assistant_service = {
    source_s3_bucket = "rahul-assistant-service",
    dest_gcs_bucket  = "gcp-rahul-assistant-service-dev"
    # bucket_exclusion_prefix = ""
  },
  rahul_atlas_development = {
    source_s3_bucket = "rahul-atlas-development",
    dest_gcs_bucket  = "gcp-rahul-atlas-development"
    # bucket_exclusion_prefix = ""
  },
  rahul_atlas_ui = {
    source_s3_bucket = "rahul-atlas-ui",
    dest_gcs_bucket  = "gcp-rahul-atlas-ui"
    # bucket_exclusion_prefix = ""
  },
  rahul_audit_log_data_pipeline_staging_bucket = {
    source_s3_bucket = "rahul-audit-log-data-pipeline-staging-bucket",
    dest_gcs_bucket  = "rahul-audit-log-data-pipeline-staging-bucket"
    # bucket_exclusion_prefix = ""
  },
  rahul_campus_app_us_east_1_staging = {
    source_s3_bucket = "rahul-campus-app-us-east-1-staging",
    dest_gcs_bucket  = "gcp-rahul-campus-app-us-east4-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_dashboard_development = {
    source_s3_bucket = "rahul-dashboard-development",
    dest_gcs_bucket  = "gcp-rahul-dashboard-development"
    # bucket_exclusion_prefix = ""
  },
  rahul_exports_staging = {
    source_s3_bucket = "rahul-exports-staging",
    dest_gcs_bucket  = "gcp-rahul-exports-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_extensions = {
    source_s3_bucket        = "rahul-extensions",
    dest_gcs_bucket         = "gcp-rahul-extensions-dev"
    bucket_exclusion_prefix = "production"
  },
  rahul_guest_ui_staging = {
    source_s3_bucket = "rahul-guest-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-guest-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_insights_data_ingestion_staging_snowflake = {
    source_s3_bucket = "rahul-insights-data-ingestion-staging-snowflake",
    dest_gcs_bucket  = "gcp-rahul-insights-data-ingestion-staging-snowflake"
    # bucket_exclusion_prefix = ""
  },
  rahul_insights_ui_staging = {
    source_s3_bucket = "rahul-insights-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-insights-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_jenkins_backups = {
    source_s3_bucket = "rahul-jenkins-backups",
    dest_gcs_bucket  = "gcp-rahul-jenkins-backups"
    # bucket_exclusion_prefix = ""
  },
  rahul_rooms = {
    source_s3_bucket = "rahul-rooms",
    dest_gcs_bucket  = "gcp-rahul-rooms-dev"
    # bucket_exclusion_prefix = ""
  },
  rahul_schedule_ui_staging = {
    source_s3_bucket = "rahul-schedule-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-schedule-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_scim_user_request_staging_env = {
    source_s3_bucket = "rahul-scim-user-request-staging-env",
    dest_gcs_bucket  = "gcp-rahul-scim-user-request-staging-env"
    # bucket_exclusion_prefix = ""
  },
  rahul_setup_ui_staging = {
    source_s3_bucket = "rahul-setup-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-setup-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_status_board = {
    source_s3_bucket = "rahul-status-board",
    dest_gcs_bucket  = "gcp-rahul-status-board-dev"
    # bucket_exclusion_prefix = ""
  },
  rahul_swagger = {
    source_s3_bucket = "rahul-swagger",
    dest_gcs_bucket  = "gcp-rahul-swagger"
    # bucket_exclusion_prefix = ""
  },
  rahul_terraform_state_build = {
    source_s3_bucket = "rahul-terraform-state-build",
    dest_gcs_bucket  = "gcp-rahul-terraform-state-build"
    # bucket_exclusion_prefix = ""
  },
  rahul_tickets_us_east_1_staging = {
    source_s3_bucket = "rahul-tickets-us-east-1-staging",
    dest_gcs_bucket  = "gcp-rahul-tickets-us-east4-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_user_upload_ui_staging = {
    source_s3_bucket = "rahul-user-upload-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-user-upload-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahul_visits_ui_staging = {
    source_s3_bucket = "rahul-visits-ui-staging",
    dest_gcs_bucket  = "gcp-rahul-visits-ui-staging"
    # bucket_exclusion_prefix = ""
  },
  rahulkit = {
    source_s3_bucket = "rahulkit",
    dest_gcs_bucket  = "gcp-rahulkit"
    # bucket_exclusion_prefix = ""
  },
  rahulkit_rbndev_com = {
    source_s3_bucket = "rahulkit.rbndev.com",
    dest_gcs_bucket  = "gcp-rahulkit-rbndev-com"
    # bucket_exclusion_prefix = ""
  },
  rahul = {
    source_s3_bucket = "rahul",
    dest_gcs_bucket  = "gcp-rahul"
    # bucket_exclusion_prefix = ""
  },
  rahulstrap = {
    source_s3_bucket = "rahulstrap",
    dest_gcs_bucket  = "gcp-rahulstrap"
    # bucket_exclusion_prefix = ""
  },
  staging_insights_rds_exports = {
    source_s3_bucket = "staging-insights-rds-exports",
    dest_gcs_bucket  = "gcp-staging-insights-rds-exports"
    # bucket_exclusion_prefix = ""
  },
  staging_rahul_data_lake = {
    source_s3_bucket = "staging-rahul-data-lake",
    dest_gcs_bucket  = "gcp-staging-rahul-data-lake"
    # bucket_exclusion_prefix = ""
  },
  staging_workplace_dashboard = {
    source_s3_bucket = "staging-workplace-dashboard",
    dest_gcs_bucket  = "gcp-staging-workplace-dashboard"
    # bucket_exclusion_prefix = ""
  },
  reports_development_rahul_com = {
    source_s3_bucket = "reports-development.rahul.com",
    dest_gcs_bucket  = "gcp-reports-development-rahul-com"
    # bucket_exclusion_prefix = ""
  }
}


