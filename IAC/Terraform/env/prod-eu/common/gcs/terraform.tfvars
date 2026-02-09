project_id = "rahul-production-eu"

gcs_bucket = {
  "prod-eu-tf-state-eu-west3-gcs" = {
    app_name           = "prod-eu-tf-state-eu-west3-gcs"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "state-file"
      region      = "europe-west3"
    }
    retention_policy = null
  }
  "prod-pgsql-dump-eu-west3-gcs" = {
    app_name           = "prod-pgsql-dump-eu-west3-gcs"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "pgsql-dump"
      region      = "europe-west3"
    }
    retention_policy = null
  }
  "gcp-badge-presence-collector-eu-west3-production" = {
    app_name           = "gcp-badge-presence-collector-eu-west3-production"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "badge-presence-collector"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-dashboard-bucket-production-eu" = {
    app_name           = "gcp-dashboard-bucket-production-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "dashboard-bucket"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-integration-lambda-bucket-production-eu-west3" = {
    app_name           = "gcp-integration-lambda-bucket-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "-integration-lambda-bucket"
      region      = "europe-west3"
    }
    retention_policy = null
  },

  "gcp-health-checkpoints-production-eu-west3" = {
    app_name           = "gcp-health-checkpoints-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "health-checkpoints"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-landfill-entity-fetcher-results-bucket-production-eu-west3" = {
    app_name           = "gcp-landfill-entity-fetcher-results-bucket-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "landfill-entity-fetcher-results-bucket"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-prod-de-insights-rds-exports" = {
    app_name           = "gcp-prod-de-insights-rds-exports"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "prod-insights-rds-exports"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-production-eu-west3-rahul-data-lake" = {
    app_name           = "gcp-production-eu-west3-rahul-data-lake"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "production-data-lake"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-production-workplace-dashboard-eu" = {
    app_name           = "gcp-production-workplace-dashboard-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "production-workplace-dashboard-eu"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-eu-bucket-allow-object-access/true'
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
  "gcp-production-workplace-management-eu" = {
    app_name           = "gcp-production-workplace-management-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "production-workplace-management-eu"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-arrival-display-production-eu" = {
    app_name           = "gcp-rahul-arrival-display-production-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "arrival-display"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-atlas-eu-west3" = {
    app_name           = "gcp-rahul-atlas-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "atlas"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
    cors = [
      {
        origin          = ["*"]
        method          = ["GET"]
        response_header = ["ETag"]
        max_age_seconds = 3000
      }
    ]
  },
  "gcp-rahul-dashboard-production-eu" = {
    app_name           = "gcp-rahul-dashboard-production-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "dashboard"
      region      = "europe-west3"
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
  "gcp-rahul-exports-production-de" = {
    app_name           = "gcp-rahul-exports-production-de"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "exports"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-rahul-floorplans-eu-west3" = {
    app_name           = "gcp-rahul-floorplans-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "floorplans"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-guest-ui-production-eu-west3" = {
    app_name           = "gcp-rahul-guest-ui-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "guest-ui"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-dashboard-shell-bucket-production-eu-west3" = {
    app_name           = "gcp-dashboard-shell-bucket-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "dashboard-shell"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-hybrid-index-production-eu" = {
    app_name           = "gcp-rahul-hybrid-index-production-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "hybrid-index"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-rahul-images-eu-west3" = {
    app_name           = "gcp-rahul-images-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "images"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
    iam_members = [
      {
        member = "allUsers"
        role   = "roles/storage.objectViewer"
    }]
  },
  "gcp-rahul-insights-data-ingestion-de-production-snowflake" = {
    app_name           = "gcp-rahul-insights-data-ingestion-de-production-snowflake"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "insights-data-ingestion-snowflake"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-rahul-insights-ui-production-eu-west3" = {
    app_name           = "gcp-rahul-insights-ui-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "insights-ui"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-schedule-ui-production-eu-west3" = {
    app_name           = "gcp-rahul-schedule-ui-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "schedule-ui"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-scim-user-request-prod-eu" = {
    app_name           = "gcp-rahul-scim-user-request-prod-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "scim-user-request"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "gcp-rahul-setup-ui-production-eu-west3" = {
    app_name           = "gcp-rahul-setup-ui-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "setup-ui"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-status-board-production-eu-west3" = {
    app_name           = "gcp-rahul-status-board-production-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "status-board"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-tickets-eu-west3-production" = {
    app_name           = "gcp-rahul-tickets-eu-west3-production"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "tickets"
      region      = "europe-west3"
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
          "*.prod-eu.rahuldev.co",
          "dashboard.prod-eu.rahuldev.co",
          "https://dashboard.prod-eu.rahuldev.co",
          "*.rahul.eu",
          "dashboard.rahul.eu",
          "https://dashboard.rahul.eu"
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
  "gcp-rahul-visits-ui-eu-west3-production" = {
    app_name           = "gcp-rahul-visits-ui-eu-west3-production"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "visits-ui"
      region      = "europe-west3"
    }
    retention_policy = null
    tag_bindings     = ["tagValues/281479044958147"] # This value represents the ID of the GCP tag: 'rahul-production-eu/prod-us-bucket-allow-object-access/true'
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
  "gcp-rahul-otel-lambda-config-production-de-eu-west3" = {
    app_name           = "gcp-rahul-otel-lambda-config-production-de-eu-west3"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "otel-lambda-config"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "production-eu-cloud-function-source-eu-west3-gcs" = {
    app_name           = "production-eu-cloud-function-source-eu-west3-gcs"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "cloud-function-source"
      region      = "europe-west3"
    }
    retention_policy = null
  },
  "insights-cloudsql-exports-prod-eu" = {
    app_name           = "insights-cloudsql-exports-prod-eu"
    location           = "europe-west3"
    versioning         = true
    storage_class      = "STANDARD"
    bucket_policy_only = true
    force_destroy      = false
    enable_neg         = false
    data_locations     = []
    labels = {
      environment = "prod-eu"
      purpose     = "insights-cloudsql-exports-prod-eu"
      region      = "europe-west3"
    }
    retention_policy = null
    iam_members = [
      {
        member = "serviceAccount:k7x800000@sfc-eufrankfurt-1-g4a.iam.gserviceaccount.com"
        role   = "roles/storage.objectViewer"
      },
      {
        member = "serviceAccount:k7x800000@sfc-eufrankfurt-1-g4a.iam.gserviceaccount.com"
        role   = "projects/rahul-production-eu/roles/snowflake_storage_role"
      },
    ]
  }
}

gcs_managed_folders = {
  folder_01 = {
    bucket_name   = "gcp-rahul-atlas-eu-west3"
    bucket_folder = "atlas/static-maps/"
  }
}

gcs_managed_folder_iam_bindings = {
  folder_iam_binding_01 = {
    bucket_name   = "gcp-rahul-atlas-eu-west3"
    bucket_folder = "atlas/static-maps/"
    member        = "allUsers"
    role          = "roles/storage.objectViewer"
  }
}
