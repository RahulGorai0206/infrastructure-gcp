project_id = "rbn-development"

gcs_bucket = {
  bucket_01 = {
    app_name           = "dev-tf-state-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "terraform-state"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_02 = {
    app_name           = "gcp-badge-presence-collector-us-east4-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-collection"
      region      = "us-east4"
    }
    retention_policy = null
    iam_members = [
      {
        member = "serviceAccount:dev-terraform-sa@rbn-development.iam.gserviceaccount.com"
        role   = "roles/storage.objectViewer"
    }]
  }
  bucket_03 = {
    app_name           = "gcp-boards-staging-rahul-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "web-assets"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_04 = {
    app_name           = "gcp-dashboard-host-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "web-hosting"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_05 = {
    app_name           = "gcp-data-staging-rahul-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-data"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_06 = {
    app_name           = "gcp-extensions-staging-rahul-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-extensions"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_07 = {
    app_name           = "gcp-integration-lambda-bucket-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "lambda-functions"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_08 = {
    app_name           = "gcp-health-checkpoints-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "health-checks"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    retention_policy = null
  }
  bucket_09 = {
    app_name           = "gcp-landfill-entity-fetcher-results-bucket-staging-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-processing-results"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_10 = {
    app_name           = "gcp-maven-rahul-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "maven-repository"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_11 = {
    app_name           = "gcp-redshift-migration-staging-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "database-migration"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_12 = {
    app_name           = "gcp-retention-entity-fetcher-results-bucket-staging-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-retention"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_13 = {
    app_name           = "gcp-rahul-arrival-display-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "web-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    lifecycle_rules  = []
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_14 = {
    app_name           = "gcp-rahul-assistant-frontend-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_15 = {
    app_name           = "gcp-rahul-assistant-service-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-storage"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_16 = {
    app_name           = "gcp-rahul-atlas-development"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-storage"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
  }
  bucket_17 = {
    app_name           = "gcp-rahul-atlas-ui"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_18 = {
    app_name           = "rahul-audit-log-data-pipeline-staging-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-pipeline"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_19 = {
    app_name           = "gcp-rahul-campus-app-us-east4-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-storage"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_20 = {
    app_name           = "gcp-rahul-dashboard-development"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_21 = {
    app_name           = "gcp-rahul-exports-staging"
    location           = "us-east4"
    versioning         = false
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-exports"
      region      = "us-east4"
    }
    lifecycle_rules = [
      {
        action = {
          type = "Delete"
        }
        condition = {
          age = 3
        }
      }
    ]
    soft_delete_policy = {
      retention_duration_seconds = 0
    }
    retention_policy = null
  }
  bucket_22 = {
    app_name           = "gcp-rahul-extensions-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-extensions"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  }
  bucket_23 = {
    app_name           = "gcp-rahul-guest-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    lifecycle_rules  = []
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_24 = {
    app_name           = "gcp-rahul-insights-data-ingestion-staging-snowflake"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-ingestion"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_25 = {
    app_name           = "gcp-rahul-insights-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_26 = {
    app_name           = "gcp-rahul-jenkins-backups"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "jenkins-backups"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_27 = {
    app_name           = "gcp-rahul-rooms-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "application-storage"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_28 = {
    app_name           = "gcp-rahul-schedule-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_29 = {
    app_name           = "gcp-rahul-scim-user-request-staging-env"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "scim-requests"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_30 = {
    app_name           = "gcp-rahul-setup-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_31 = {
    app_name           = "gcp-rahul-status-board-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "web-assets"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    website = {
      main_page_suffix = "develop/index.html"
      not_found_page   = "develop/index.html"
    }
  }
  bucket_32 = {
    app_name           = "gcp-rahul-swagger"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "api-docs"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_33 = {
    app_name           = "gcp-rahul-terraform-state-build"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "terraform-state"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_34 = {
    app_name           = "gcp-rahul-tickets-us-east4-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "ticketing-data"
      region      = "us-east4"
    }
    cors = [
      {
        origin = [
          "*.localhost",
          "http://127.0.0.1",
          "https://127.0.0.1",
          "http://localhost",
          "https://localhost",
          "http://localhost:*",
          "https://localhost:*",
          "http://127.0.0.1:*",
          "https://127.0.0.1:*",
          "http://localhost:3004",
          "https://localhost:3004",
          "http://localhost:3001",
          "https://localhost:3001",
          "http://127.0.0.1:3004",
          "https://127.0.0.1:3004",
          "http://127.0.0.1:3001",
          "https://127.0.0.1:3001",
          "*.rahuldev.co",
          "dashboard.rahuldev.co",
          "https://dashboard.rahuldev.co"
        ]
        method = ["HEAD", "GET", "PUT", "POST", "DELETE"]
        response_header = [
          "Content-Disposition",
          "Content-Encoding",
          "ETag",
          "Transfer-Encoding",
          "x-amz-request-id",
          "x-amz-id-2"
        ]
        max_age_seconds = 10
      }
    ]
    retention_policy = null
    lifecycle_rules = [{
      action = {
        type = "Delete"
      }
      condition = {
        age            = 1
        matches_prefix = ["temp/"]
      }
    }]
  }
  bucket_35 = {
    app_name           = "gcp-rahul-user-upload-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "user-uploads"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  }
  bucket_36 = {
    app_name           = "gcp-rahul-visits-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_37 = {
    app_name           = "gcp-rahulkit"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "tool-kit-assets"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_38 = {
    app_name           = "gcp-rahulkit-rbndev-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "tool-kit-assets"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
  }
  bucket_39 = {
    app_name           = "gcp-rahul"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "general-storage"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET", "HEAD", "POST", "PUT"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  }
  bucket_40 = {
    app_name           = "gcp-rahulstrap"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "bootstrap-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin = ["*"]
        method = ["GET"]
      }
    ]
    retention_policy = null
  }
  bucket_41 = {
    app_name           = "gcp-staging-insights-rds-exports"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "database-exports"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_42 = {
    app_name           = "gcp-staging-rahul-data-lake"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "data-lake"
      region      = "us-east4"
    }
    retention_policy = null
  }
  bucket_43 = {
    app_name           = "gcp-staging-workplace-dashboard"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET", "HEAD"]
        max_age_seconds = 0
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
    retention_policy = null
  },
  bucket_44 = {
    app_name           = "gcp-reports-development-rahul-com"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "gcp-reports"
      region      = "us-east4"
    }
    tag_bindings = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin = ["*"]
        method = ["GET", "HEAD"]
      }
    ]
    retention_policy = null
  },
  bucket_45 = {
    app_name           = "dev-debezium-kafka-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "gcp-reports"
      region      = "us-east4"
    }
    retention_policy = null
  },
  bucket_46 = {
    app_name           = "dev-cloud-function-source-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    cors = [
      {
        origin          = ["https://*.cloud.google.com", "https://*.corp.google.com", "https://*.corp.google.com:*", "https://*.cloud.google", "https://*.byoid.goog"]
        method          = ["GET"]
        response_header = []
        max_age_seconds = 0
      }
    ]
    force_destroy  = false
    enable_neg     = false
    data_locations = []
    labels = {
      environment = "dev"
      purpose     = "cloud-function-source"
      region      = "us-east4"
    }
    retention_policy = null
  },
  bucket_47 = {
    app_name           = "rahul-gcs-data-stage"
    location           = "us-east1"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "rahul-gcs-data-stage"
      region      = "us-east1"
    }
    retention_policy = null
  },
  bucket_48 = {
    app_name           = "retention-entity-fetcher-results-bucket-staging-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "retention-entity-fetcher"
      region      = "us-east4"
    }
    retention_policy = null
  },
  bucket_49 = {
    app_name           = "staging-rahul-data-lake"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "dataflow"
      region      = "us-east4"
    }
    retention_policy = null
  },
  bucket_50 = {
    app_name           = "insights-cloudsql-exports-dev"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "insights-cloudsql-exports-dev"
      region      = "us-east4"
    }
    retention_policy = null
    iam_members = [
      {
        member = "serviceAccount:cyunrwahhh@va3-22da.iam.gserviceaccount.com"
        role   = "roles/storage.objectViewer"
      },
      {
        member = "serviceAccount:uxfcmfgitk@va3-22da.iam.gserviceaccount.com"
        role   = "roles/storage.objectViewer"
      },
      {
        member = "serviceAccount:cyunrwahhh@va3-22da.iam.gserviceaccount.com"
        role   = "projects/rbn-development/roles/snowflake_storage_role"
      },
      {
        member = "serviceAccount:uxfcmfgitk@va3-22da.iam.gserviceaccount.com"
        role   = "projects/rbn-development/roles/snowflake_storage_role"
      }
    ]
  },
  # bucket_51 = {
  #   app_name           = "gcp-rahul-status-board-staging"
  #   location           = "us-east4"
  #   versioning         = true
  #   storage_class      = "STANDARD"
  #   bucket_policy_only = true
  #   force_destroy      = false
  #   enable_neg         = false
  #   data_locations     = []
  #   labels = {
  #     environment = "dev"
  #     purpose     = "frontend-assets"
  #     region      = "us-east4"
  #   }
  #   cors = [
  #     {
  #       origin          = ["*"]
  #       method          = ["GET"]
  #       response_header = ["Content-Type", "ETag"]
  #       max_age_seconds = 3000
  #     }
  #   ]
  #   retention_policy = null
  #   lifecycle_rules  = []
  #   tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
  #   iam_members = [
  #     {
  #       member = "allUsers"
  #       role   = "roles/storage.objectViewer"
  #   }]
  #   website = {
  #     main_page_suffix = "index.html"
  #     not_found_page   = "index.html"
  #   }
  # },
  bucket_52 = {
    app_name           = "gcp-dashboard-shell-bucket-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "web-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin = [
          "http://127.0.0.1",
          "https://127.0.0.1",
          "http://localhost",
          "https://localhost",
          "http://localhost:3000",
          "https://localhost:3000 ",
          "http://127.0.0.1:3000",
          "https://127.0.0.1:3000",
          "https://dashboard.rahuldev.co",
          "https://shell.rahuldev.co"
        ]
        method          = ["GET", "HEAD"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    lifecycle_rules  = []
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  },
  bucket_53 = {
    app_name           = "gcp-rahul-floor-plan-manager-ui-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  },
  bucket_54 = {
    app_name           = "gcp-dev-workplace-management"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET", "HEAD"]
        max_age_seconds = 0
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  }
  bucket_55 = {
    app_name           = "gcp-rahul-agent-chat-bucket-staging"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "dev"
      purpose     = "frontend-assets"
      region      = "us-east4"
    }
    cors = [
      {
        origin          = ["*"]
        method          = ["GET", "HEAD"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    retention_policy = null
    lifecycle_rules  = []
    tag_bindings     = ["tagValues/281482247155334"] # This value represents the ID of the GCP tag: 'rbn-development/dev-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html" # Enables SPA routing
    }
  }
}

gcs_managed_folder_iam_bindings = {
  folder_iam_binding_01 = {
    bucket_name   = "gcp-rahul-atlas-development"
    bucket_folder = "atlas/static-maps/"
    member        = "allUsers"
    role          = "roles/storage.objectViewer"
  }
}
