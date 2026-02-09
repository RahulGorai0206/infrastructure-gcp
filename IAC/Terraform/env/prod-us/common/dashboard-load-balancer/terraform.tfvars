host_project_id    = "rahul-management"
service_project_id = "rahul-production-us"

# --- Component Naming ---
address_name            = "prod-us-dashboard-service-static-ip"
url_map_name            = "prod-us-dashboard-service-ext-lb"
path_matcher_name       = "prod-us-dashboard-service-pm-01"
target_https_proxy_name = "prod-us-dashboard-target-proxy-01"
forwarding_rule_name    = "prod-us-dashboard-service-fr-01"

# --- Routing Configuration ---
# All domains the load balancer should respond to. These are used for the URL Map's host rules.
domains = ["dashboard.prod-us.rahuldev.co", "dashboard.rahul.com"]

# --- DNS Activation Control ---
# Only create the A record for the pre-cutover domain initially.
# To perform the cutover, add "dashboard.rahul.com" to this list and apply.
dns_a_record_domains = ["dashboard.prod-us.rahuldev.co", "dashboard.rahul.com"]
default_service_key  = "dashboard-service"

# --- Certificate Configuration ---
# The module will operate in multi-certificate mode because the `managed_certificates` map is provided.
cloudflare_api_token_secret_name = "prod_us_cloudflare-api-key-secret"
certificate_map_name             = "prod-us-dashboard-service-cert-map"

managed_certificates = {
  "prod-us-dashboard-service-cert-pre-cutover" = {
    domain_name = "dashboard.prod-us.rahuldev.co"
    description = "Pre DNS Cutover certificate for Prod-US"
    zone_id     = "blank" # <-- Zone ID for rahuldev.co
  },
  "prod-us-dashboard-service-cert" = {
    domain_name = "dashboard.rahul.com"
    description = "Production-US certificate"
    zone_id     = "blank" # <-- Zone ID for rahul.com
  }
}

# --- Backend Configuration ---
backend_buckets = {
  "insights-ui" = {
    bucket_name     = "gcp-rahul-insights-ui-production-us-east4"
    gcs_bucket_name = "gcp-rahul-insights-ui-production-us-east4"
    description     = "Backend bucket for insights UI assets."
    route_rules     = [{ priority = 90, paths = ["/*/insights", "/*/insights/**"] }]
  },
  "visits-ui" = {
    bucket_name     = "gcp-rahul-visits-ui-us-east4-production"
    gcs_bucket_name = "gcp-rahul-visits-ui-us-east4-production"
    description     = "Backend bucket for visits UI assets."
    route_rules     = [{ priority = 100, paths = ["/*/visits", "/*/visits/**"] }]
  },
  "schedule-ui" = {
    bucket_name     = "gcp-rahul-schedule-ui-production-us-east4"
    gcs_bucket_name = "gcp-rahul-schedule-ui-production-us-east4"
    description     = "Backend bucket for schedule UI assets."
    route_rules     = [{ priority = 120, paths = ["/*/schedule/information", "/*/schedule/information/**", "/*/schedule/meeting-rooms", "/*/schedule/meeting-rooms/**", "/*/schedule/week", "/*/schedule/week/**"] }]
  },
  "setup-ui" = {
    bucket_name     = "gcp-rahul-setup-ui-production-us-east4"
    gcs_bucket_name = "gcp-rahul-setup-ui-production-us-east4"
    description     = "Backend bucket for setup UI assets."
    route_rules     = [{ priority = 130, paths = ["/*/setup", "/*/setup/**"] }]
  },
  # "dashboard-shell" = {
  #   bucket_name     = "gcp-dashboard-shell-bucket-production-us"
  #   gcs_bucket_name = "gcp-dashboard-shell-bucket-production-us"
  #   description     = "Backend bucket for dashboard shell assets."
  #   route_rules     = [{ priority = 160, paths = ["/shell/*"] }]
  # },
  "workplace-dashboard" = {
    bucket_name     = "gcp-production-workplace-dashboard-us"
    gcs_bucket_name = "gcp-production-workplace-dashboard-us"
    description     = "Backend bucket for workplace dashboard UI assets."
    route_rules     = [{ priority = 170, paths = ["/*/workplace-dashboard", "/*/workplace-dashboard/**"] }]
  },
  # "floor-plan-manager-ui" = {
  #   bucket_name     = "gcp-rahul-floor-plan-manager-ui-production-us"
  #   gcs_bucket_name = "gcp-rahul-floor-plan-manager-ui-production-us"
  #   description     = "Backend bucket for floor-plan-manager UI assets."
  #   route_rules     = [{ priority = 180, paths = ["/*/floor-plan-manager", "/*/floor-plan-manager/**"] }]
  # },
}

backend_services = {
  "dashboard-service" = {
    service_name = "prod-us-dashboard-service-backend-service"
    neg_name     = "prod-us-dashboard-service-us-east4-neg"
    neg_region   = "us-east4"
    log_config = {
      enable      = true
      sample_rate = 0.05
    }
    route_rules = [
      { priority = 1, paths = ["/api/support/release"] },
      { priority = 2, paths = ["/api/**", "/sso/**"] },
      { priority = 60, paths = ["/img/**", "/languages/*.json"] }
    ]
  },
  "tickets-ui" = {
    service_name = "prod-us-tickets-ui-backend-service"
    neg_name     = "prod-us-tickets-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules = [
      { priority = 10, paths = ["/*/tickets/static/**"] },
      { priority = 11, paths = ["/*/tickets", "/*/tickets/**"] }
    ]
  },
  "people-ui" = {
    service_name = "prod-us-people-ui-backend-service"
    neg_name     = "prod-us-people-ui-neg"
    neg_region   = "us-east4"
    route_rules = [
      { priority = 20, paths = ["/*/people/static/**"] },
      { priority = 21, paths = ["/*/people", "/*/people/"] }
    ]
  },
  "deliveries-ui" = {
    service_name = "prod-us-deliveries-ui-backend-service"
    neg_name     = "prod-us-deliveries-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = [{ priority = 110, paths = ["/*/deliveries", "/*/deliveries/**"] }]
  },
  "user-upload-ui" = {
    service_name = "prod-us-user-upload-ui-backend-service"
    neg_name     = "prod-us-user-upload-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = [{ priority = 140, paths = ["/*/user-upload/**"] }]
  },
  "office-ui" = {
    service_name = "prod-us-office-ui-backend-service"
    neg_name     = "prod-us-office-ui-neg"
    neg_region   = "us-east4"
    route_rules  = [{ priority = 150, paths = ["/*/officeV2", "/*/officeV2/**"] }]
  },
  "workplace-management-ui" = {
    service_name = "prod-us-workplace-management-ui-backend-service"
    neg_name     = "prod-us-workplace-management-ui-us-east4-neg"
    neg_region   = "us-east4"
    route_rules  = [{ priority = 155, paths = ["/*/workplace-management", "/*/workplace-management/**"] }]
  },
}
