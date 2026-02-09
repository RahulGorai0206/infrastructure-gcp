module "dashboard_load_balancer" {
  source = "../../../../modules/dashboard-ext-app-load-balancer"

  # --- Core Project and Naming Configuration ---
  host_project_id    = var.host_project_id
  service_project_id = var.service_project_id
  domains            = var.domains

  # --- Component Naming ---
  address_name            = var.address_name
  url_map_name            = var.url_map_name
  path_matcher_name       = var.path_matcher_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name

  # --- Backend and Routing Configuration ---
  backend_buckets     = var.backend_buckets
  backend_services    = var.backend_services
  default_service_key = var.default_service_key

  # --- Certificate Configuration ---
  # The underlying module is backward-compatible. We are using the multi-certificate
  # mode by providing the `managed_certificates` map. This causes the module to
  # ignore the single-certificate variables (`certificate_name`, `cloudflare_zone_id`).
  certificate_map_name             = var.certificate_map_name
  managed_certificates             = var.managed_certificates
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name
  dns_a_record_domains             = var.dns_a_record_domains
  certificate_location             = var.certificate_location
  certificate_description          = var.certificate_description
}
