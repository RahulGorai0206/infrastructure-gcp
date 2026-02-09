module "static_apps_lb" {
  source = "../../../../modules/ext-static-app-lb"

  host_project_id    = var.host_project_id
  service_project_id = var.service_project_id

  # Hostname to bucket mappings
  hostname_bucket_map = var.hostname_bucket_map

  # All hostnames for certificate
  domains = var.domains

  # Resource naming
  address_name            = var.address_name
  certificate_name        = var.certificate_name
  url_map_name            = var.url_map_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name

  # Cloudflare configuration
  cloudflare_zone_id               = var.cloudflare_zone_id
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name
  certificate_location             = var.certificate_location

  # HTTP to HTTPS redirect
  enable_http_redirect = var.enable_http_redirect

  # Default security headers
  default_custom_response_headers = var.default_custom_response_headers

  # Enable public access and website configuration
  enable_public_access = true
}

