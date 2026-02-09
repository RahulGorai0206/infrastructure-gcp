project_id = "rahul-production-us"

gcs_bucket = {
  "prod-us-tf-state-us-east4-gcs" = {
    app_name           = "prod-us-tf-state-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "state-file"
      region      = "us-east4"
    }
    retention_policy = null
  }
  "prod-pgsql-dump-us-east4-gcs" = {
    app_name           = "prod-pgsql-dump-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "pgsql-dump"
      region      = "us-east4"
    }
    retention_policy = null
  }
  "gcp-badge-presence-collector-us-east4-production" = {
    app_name           = "gcp-badge-presence-collector-us-east4-production"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "badge-presence-collector"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-dashboard-bucket-production-us" = {
    app_name           = "gcp-dashboard-bucket-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "dashboard-bucket"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-integration-lambda-bucket-production-us-east4" = {
    app_name           = "gcp-integration-lambda-bucket-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "-integration-lambda-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  },

  "gcp-health-checkpoints-production-us-east4" = {
    app_name           = "gcp-health-checkpoints-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "health-checkpoints"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-landfill-entity-fetcher-results-bucket-production-us-east4" = {
    app_name           = "gcp-landfill-entity-fetcher-results-bucket-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "landfill-entity-fetcher-results-bucket"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-prod-us-insights-rds-exports" = {
    app_name           = "gcp-prod-us-insights-rds-exports"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "prod-insights-rds-exports"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-production-us-east4-rahul-data-lake" = {
    app_name           = "gcp-production-us-east4-rahul-data-lake"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "production-data-lake"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-production-workplace-dashboard-us" = {
    app_name           = "gcp-production-workplace-dashboard-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "production-workplace-dashboard-us"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"] # This value represents the ID of the GCP tag: 'rahul-production-us/prod-us-bucket-allow-object-access/true'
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
  },
  "gcp-production-workplace-management-us" = {
    app_name           = "gcp-production-workplace-management-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "production-workplace-management-us"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  },
  "gcp-rahul-arrival-display-production-us" = {
    app_name           = "gcp-rahul-arrival-display-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "arrival-display"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
      }
    ]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  },
  "gcp-rahul-atlas-us-east4" = {
    app_name           = "gcp-rahul-atlas-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "atlas"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
  },
  "gcp-rahul-dashboard-production-us" = {
    app_name           = "gcp-rahul-dashboard-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "dashboard"
      region      = "us-east4"
    }
    retention_policy = null
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
  },
  "gcp-rahul-exports-production-us" = {
    app_name           = "gcp-rahul-exports-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "exports"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-rahul-floorplans-us-east4" = {
    app_name           = "gcp-rahul-floorplans-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "floorplans"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  },
  "gcp-rahul-guest-ui-production" = {
    app_name           = "gcp-rahul-guest-ui-production"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "guest-ui"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  },
  "gcp-dashboard-shell-bucket-production" = {
    app_name           = "gcp-dashboard-shell-bucket-production"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "dashboard-shell"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["Content-Type", "ETag"]
        max_age_seconds = 3000
      }
    ]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
  },
  "gcp-rahul-hybrid-index-production-us" = {
    app_name           = "gcp-rahul-hybrid-index-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "hybrid-index"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-rahul-images-us-east4" = {
    app_name           = "gcp-rahul-images-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "images"
      region      = "us-east4"
    }
    cors = [
      {
        origin = ["*"]
        method = ["GET", "HEAD"]
      }
    ]
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-rahul-insights-data-ingestion-us-production-snowflake" = {
    app_name           = "gcp-rahul-insights-data-ingestion-us-production-snowflake"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "insights-data-ingestion-snowflake"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-rahul-insights-ui-production-us-east4" = {
    app_name           = "gcp-rahul-insights-ui-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "insights-ui"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  "gcp-rahul-schedule-ui-production-us-east4" = {
    app_name           = "gcp-rahul-schedule-ui-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "schedule-ui"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  "gcp-rahul-scim-user-request-prod-us" = {
    app_name           = "gcp-rahul-scim-user-request-prod-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "scim-user-request"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "gcp-rahul-setup-ui-production-us-east4" = {
    app_name           = "gcp-rahul-setup-ui-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "setup-ui"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  "gcp-rahul-status-board-production-us-east4" = {
    app_name           = "gcp-rahul-status-board-production-us-east4"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "status-board"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
    website = {
      main_page_suffix = "master/index.html"
      not_found_page   = "master/index.html"
    }
  },
  "gcp-rahul-tickets-us-east4-production" = {
    app_name           = "gcp-rahul-tickets-us-east4-production"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "tickets"
      region      = "us-east4"
    }
    retention_policy = null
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
          "*.prod-us.rahuldev.co",
          "dashboard.prod-us.rahuldev.co",
          "https://dashboard.prod-us.rahuldev.co",
          "*.rahul.com",
          "dashboard.rahul.com",
          "https://dashboard.rahul.com"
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
    lifecycle_rules = [{
      action = {
        type = "Delete"
      }
      condition = {
        age            = 1
        matches_prefix = ["temp/"]
      }
    }]
  },
  "gcp-rahul-visits-ui-us-east4-production" = {
    app_name           = "gcp-rahul-visits-ui-us-east4-production"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "visits-ui"
      region      = "us-east4"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281480818965129"]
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
  "gcp-rahul-otel-lambda-config-production-us" = {
    app_name           = "gcp-rahul-otel-lambda-config-production-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "otel-lambda-config"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "production-us-cloud-function-source-us-east4-gcs" = {
    app_name           = "production-us-cloud-function-source-us-east4-gcs"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "cloud-function-source"
      region      = "us-east4"
    }
    retention_policy = null
  },
  "insights-cloudsql-exports-prod-us" = {
    app_name           = "insights-cloudsql-exports-prod-us"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "insights-cloudsql-exports-prod-us"
      region      = "us-east4"
    }
    retention_policy = null
    iam_members = [
      {
        member = "serviceAccount:obyqtewewn@va3-22da.iam.gserviceaccount.com"
        role   = "roles/storage.objectViewer"
      },
      {
        member = "serviceAccount:obyqtewewn@va3-22da.iam.gserviceaccount.com"
        role   = "projects/rahul-production-us/roles/snowflake_storage_role"
      },
    ]
  }
  "prod-us-cloud-function-source-us-east4-gcs" = {
    app_name           = "prod-us-cloud-function-source-us-east4-gcs"
    location           = "us-east4"
    versioning         = false
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "cloud-function-source"
      region      = "us-east4"
    }
    retention_policy = null
  }
  "prod-us-gcp-rahul" = {
    app_name           = "prod-us-gcp-rahul"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "static-assets"
      region      = "us-east4"
    }
    retention_policy = null
    cors = [{
      origin          = ["*"]
      method          = ["GET", "HEAD", "OPTIONS"]
      response_header = ["*"]
      max_age_seconds = 3600
    }]
    website = {
      main_page_suffix = "index.html"
      not_found_page   = "index.html"
    }
    public_access_prevention = "inherited"
  }
  "rahul-audit-log-data-pipeline-prod-bucket" = {
    app_name           = "rahul-audit-log-data-pipeline-prod-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "audit-log-data-pipeline"
      region      = "us-east4"
    }
    retention_policy = null
  }
  "rahul-audit-log-data-pipeline-prod-us-bucket" = {
    app_name           = "rahul-audit-log-data-pipeline-prod-us-bucket"
    location           = "us-east4"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-us"
      purpose     = "audit-log-data-pipeline"
      region      = "us-east4"
    }
    retention_policy = null
  }
}

gcs_managed_folders = {
  folder_01 = {
    bucket_name   = "gcp-rahul-atlas-us-east4"
    bucket_folder = "atlas/static-maps/"
  }
}

gcs_managed_folder_iam_bindings = {
  folder_iam_binding_01 = {
    bucket_name   = "gcp-rahul-atlas-us-east4"
    bucket_folder = "atlas/static-maps/"
    member        = "allUsers"
    role          = "roles/storage.objectViewer"
  }
}
