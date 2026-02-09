service_project_id               = "rahul-production-us"
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"

service_account_configs = {
  region-tenancy-user-prod = {
    service_account_name = "region-tenancy-user-prod"
  }
}

bucket_iam_binding = {
  "bucket_iam_member_01" = {
    bucket = "prod-us-cloud-function-source-us-east4-gcs",
    role   = "roles/storage.objectViewer"
  }
}

secret_iam_bindings = {
  "secret_iam_member_01" = {
    secret_name = "prod_us_regiontenancy",
    role        = "roles/secretmanager.secretAccessor"
  }
}

cloud_run_services = [
  {
    service_name                  = "region-tenancy-user-prod"
    location                      = "us-east4"
    node_version                  = "20.9.0"
    description                   = "Cloud Run Function (2nd Gen) for region-tenancy-user-prod"
    service_account               = "region-tenancy-user-prod@rahul-production-us.iam.gserviceaccount.com"
    create_service_account        = false
    cloud_run_deletion_protection = false
    invoker_iam_disabled          = true
    ingress                       = "INGRESS_TRAFFIC_ALL"
    execution_environment         = "EXECUTION_ENVIRONMENT_GEN2"
    template_scaling = {
      min_instance_count = 0
      max_instance_count = 100 # TODO: Revert to original scaling: 5
    }
    service_labels = {
      tier   = "worker"
      env    = "prod-us"
      region = "us-east4"
    }
    vpc_access = {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces = [{
        network    = "projects/rahul-management/global/networks/prod-us-main-vpc"
        subnetwork = "projects/rahul-management/regions/us-east4/subnetworks/prod-us-vpc-access-pvt-us-east4-subnet"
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
        "PARAM_STORE_PATH" = "projects/rahul-production-us/secrets/prod_us_regiontenancy/versions/latest"
      }
      resources = {
        limits = {
          cpu    = "1000m"
          memory = "512Mi"
        }
      }
    }
    build_config = {
      source_location          = "gs://prod-us-cloud-function-source-us-east4-gcs/prod-zips/region-tenancy-user-prod/region-tenancy-user-prod.zip"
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

serverless_negs = {
  "prod-us-region-tenancy-user-prod-us-east4-neg" = {
    cloud_run_services = ["region-tenancy-user-prod"]
  },
}

/*********************************************
  Details of Google Managed External Certs
**********************************************/

certificate_name = "prod-us-region-tenancy-user-prod-cert"
domain_names = [
  "region-tenancy.prod-us.rahuldev.co",
]
location = "global"

/************************************************
  Details of External Load Balancer
*************************************************/

host_project_id = "rahul-management"

prefix               = "prod-us"
name                 = "region-tenancy-user-prod"
certificate_map_name = "prod-us-region-tenancy-user-prod-cert-map"

backend_services = {
  "region-tenancy-user-prod" = {
    protocol   = "HTTP"
    enable_cdn = false
    region     = "us-east4"
    neg_name   = "prod-us-region-tenancy-user-prod-us-east4-neg"
  },
}

default_backend_key = "region-tenancy-user-prod"
routing_rules = [
  {
    hostnames            = ["region-tenancy.prod-us.rahuldev.co"]
    default_backend_key  = "region-tenancy-user-prod"
    path_rules           = []
    path_redirects       = []
    backend_bucket_paths = []
  }
]
