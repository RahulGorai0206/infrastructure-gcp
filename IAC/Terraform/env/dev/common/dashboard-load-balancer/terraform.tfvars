host_project_id                  = "rahul-management"
service_project_id               = "rbn-development"
cloudflare_api_token_secret_name = "dev-cloudflare-api-key-secret"
cloudflare_zone_id               = "blank"
domains                          = ["dashboard.rahuldev.co"]
default_service_key              = "dashboard-service"
dns_authorization_names = {
  "dashboard.rahuldev.co" = "dev-dashboard-service-cert-dns-auth-dashboard-rahuldev-co"
}

certificate_name        = "dev-dashboard-service-cert"
address_name            = "dev-dashboard-service-static-ip"
url_map_name            = "dev-dashboard-service-ext-lb"
path_matcher_name       = "dev-dashboard-service-pm-01"
target_https_proxy_name = "dev-dashboard-target-proxy-01"
forwarding_rule_name    = "dev-dashboard-service-fr-01"

backend_buckets = {
  "insights-ui" = {
    bucket_name     = "dev-insights-ui-backend-bucket"
    gcs_bucket_name = "gcp-rahul-insights-ui-staging"
    description     = "Backend bucket for insights UI assets."
    route_rules     = [{ priority = 90, paths = ["/*/insights", "/*/insights/**"] }]
  },
  "schedule-ui" = {
    bucket_name     = "dev-schedule-ui-backend-bucket"
    gcs_bucket_name = "gcp-rahul-schedule-ui-staging"
    description     = "Backend bucket for schedule UI assets."
    route_rules = [{
      priority = 120,

      paths = [
        "/*/schedule/information",
        "/*/schedule/information/**",
        "/*/schedule/meeting-rooms",
        "/*/schedule/meeting-rooms/**",
        "/*/schedule/week",
        "/*/schedule/week/**"
      ]
    }]
  },
  "setup-ui" = {
    bucket_name     = "dev-setup-ui-backend-bucket"
    gcs_bucket_name = "gcp-rahul-setup-ui-staging"
    description     = "Backend bucket for setup UI assets."

    route_rules = [{ priority = 130, paths = ["/*/setup", "/*/setup/**"] }]
  },
  "dashboard-shell" = {
    bucket_name     = "dev-dashboard-shell-backend-bucket"
    gcs_bucket_name = "gcp-dashboard-shell-bucket-staging"
    description     = "Backend bucket for dashboard shell assets."
    route_rules = [
      # Route shell app's specific static asset paths to shell bucket
      # Only routes /static/js/** and /static/css/** to avoid affecting legacy dashboard
      # Priority 50 ensures it matches before app-specific routes but after more specific static paths
      # like /*/tickets/static/** (priority 10) and /*/people/static/** (priority 20)
      { priority = 50, paths = ["/static/js/**", "/static/css/**"] },
      { priority = 100, paths = ["/*/visits", "/*/visits/**"] },
      { priority = 160, paths = ["/shell/*"] }
    ]
  },
  "workplace-dashboard" = {
    bucket_name     = "dev-workplace-dashboard-backend-bucket"
    gcs_bucket_name = "gcp-staging-workplace-dashboard"
    description     = "Backend bucket for workplace dashboard UI assets."

    route_rules = [{ priority = 170, paths = ["/*/workplace-dashboard", "/*/workplace-dashboard/**"] }]
  },
  "floor-plan-manager-ui" = {
    bucket_name     = "dev-floor-plan-manager-ui-backend-bucket"
    gcs_bucket_name = "gcp-rahul-floor-plan-manager-ui-staging"
    description     = "Backend bucket for floor-plan-manager UI assets."
    route_rules     = [{ priority = 180, paths = ["/*/floor-plan-manager", "/*/floor-plan-manager/**"] }]
  },
  "workplace-management-ui" = {
    bucket_name     = "dev-workplace-management-ui-backend-bucket"
    gcs_bucket_name = "gcp-dev-workplace-management"
    description     = "Backend bucket for workplace-management UI assets."
    route_rules     = [{ priority = 155, paths = ["/*/workplace-management", "/*/workplace-management/**"] }]
  },
}

backend_services = {
  "dashboard-service" = {
    service_name = "dev-dashboard-service-backend-service"
    neg_name     = "dev-dashboard-service-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      { priority = 1, paths = ["/api/support/release"] },
      { priority = 2, paths = ["/api/**", "/sso/**"] },
      { priority = 60, paths = ["/img/**", "/languages/*.json"] }
    ]
  },
  "tickets-ui" = {
    service_name = "dev-tickets-ui-backend-service"
    neg_name     = "dev-tickets-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      { priority = 10, paths = ["/*/tickets/static/**"] },

      { priority = 11, paths = ["/*/tickets", "/*/tickets/**"] }
    ]
  },
  "people-ui" = {
    service_name = "dev-people-ui-backend-service"
    neg_name     = "dev-people-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      { priority = 20, paths = ["/*/people/static/**"] },
      { priority = 21, paths = ["/*/people", "/*/people/"] }
    ]
  },
  "deliveries-ui" = {
    service_name = "dev-deliveries-ui-backend-service"
    neg_name     = "dev-deliveries-ui-us-east4-neg"
    neg_region   = "us-east4"

    route_rules = [{ priority = 110, paths = ["/*/deliveries", "/*/deliveries/**"] }]
  },
  "user-upload-ui" = {
    service_name = "dev-user-upload-ui-backend-service"
    neg_name     = "dev-user-upload-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = [{ priority = 140, paths = ["/*/user-upload/**"] }]
  },
  "office-ui" = {
    service_name = "dev-office-ui-backend-service"
    neg_name     = "dev-office-ui-us-east4-neg"
    neg_region   = "us-east4"

    route_rules = [{ priority = 150, paths = ["/*/officeV2", "/*/officeV2/**"] }]
  },
}
