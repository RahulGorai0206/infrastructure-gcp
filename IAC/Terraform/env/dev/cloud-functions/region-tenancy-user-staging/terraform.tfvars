service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

service_account_configs = {
  region-tenancy-user-staging = {
    service_account_name = "region-tenancy-user-staging"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "dev-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "staging_regiontenancy",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run_services = [
  {
    service_name                     = "region-tenancy-user-staging"
    max_instance_request_concurrency = 1
    location                         = "us-east4"
    node_version                     = "20.9.0"
    description                      = "Cloud Run Function (2nd Gen) for region-tenancy-user-staging"
    service_account                  = "region-tenancy-user-staging@rbn-development.iam.gserviceaccount.com"
    create_service_account           = false
    cloud_run_deletion_protection    = true
    invoker_iam_disabled             = true
    ingress                          = "INGRESS_TRAFFIC_ALL"
    execution_environment            = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 5
    }
    service_labels = {
      tier   = "web"
      env    = "dev"
      region = "us-east4"
    }
    vpc_access = {
      egress = "ALL_TRAFFIC"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/dev-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/dev-vpc-access-pvt-us-east4-subnet"
      }]
    }
    container = {
      container_name  = "web-server"
      container_image = "us-east4-docker.pkg.dev/rbn-development/dev-us-east4-cloud-function-images-gar/region-tenancy-user-staging:v1.0.0"
      ports = [
        {
          container_port = 8080
        }
      ]
      env_vars = {
        "PARAM_STORE_PATH" = "projects/rbn-development/secrets/staging_regiontenancy/versions/2"
      }
      resources = {
        cpu_idle          = true
        startup_cpu_boost = true
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://dev-cloud-function-source-us-east4-gcs/staging-zips/region-tenancy-user-staging/region-tenancy-user-staging.zip"
      function_target          = "gcpHandler"
      base_image               = "us-east4-docker.pkg.dev/serverless-runtimes/google-22/runtimes/nodejs20" # check other base images here: https://cloud.google.com/run/docs/configuring/services/runtime-base-images?_gl=1*iof74i*_ga*MjIzOTMzNi4xNzUxOTYxMTAy*_ga_WH2QY8WWF5*czE3NTQ2NTAxMzAkbzE2MyRnMSR0MTc1NDY1MjcwMyRqMjAkbDAkaDA.#how_to_obtain_base_images
      enable_automatic_updates = true
    }
  }
]

/******************************************
  Serverless Neg configurations
*******************************************/

region = "us-east4"
# neg-name = "dev-region-tenancy-user-staging-us-east4-neg"

serverless_negs = {
  "dev-region-tenancy-user-staging-us-east4-neg" = {
    cloud_run_services = ["region-tenancy-user-staging"]
  },
}

/*********************************************
  Details of Google Managed External Certs
**********************************************/

certificate_name = "dev-region-tenancy-user-staging-cert"
domain_names = [
  "region-tenancy.rahuldev.co",
]
location = "global"

/************************************************
  Details of External Load Balancer
*************************************************/

host_project_id = "rahul-management"

prefix               = "dev"
name                 = "region-tenancy-user-staging"
certificate_map_name = "dev-region-tenancy-user-staging-cert-map"

backend_services = {
  "region-tenancy-user-staging" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "dev-region-tenancy-user-staging-us-east4-neg"
  },
}

default_backend_key = "region-tenancy-user-staging"
routing_rules = [
  {
    hostnames            = ["region-tenancy.rahuldev.co"]
    default_backend_key  = "region-tenancy-user-staging"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
