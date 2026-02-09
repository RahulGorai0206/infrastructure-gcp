module "shared_vpc_lb" {
  source = "../../../../modules/ext-app-load-balancer-weighted-backend"

  host_project_id                  = var.host_project_id
  service_project_id               = var.service_project_id
  cloudflare_zone_id               = var.cloudflare_zone_id
  cloudflare_api_token_secret_name = var.cloudflare_api_token_secret_name

  managed_certificates = var.managed_certificates
  certificate_name     = var.certificate_name

  default_service_key     = var.default_service_key
  address_name            = var.address_name
  url_map_name            = var.url_map_name
  path_matcher_name       = var.path_matcher_name
  target_https_proxy_name = var.target_https_proxy_name
  forwarding_rule_name    = var.forwarding_rule_name

  backend_buckets  = var.backend_buckets
  backend_services = var.backend_services
  depends_on       = [module.cr_negs]
}

resource "google_iap_web_backend_service_iam_member" "iap_group_access" {
  for_each = toset(var.iap_authorized_groups)

  project             = var.service_project_id
  web_backend_service = var.iap_backend_service_name
  role                = "roles/iap.httpsResourceAccessor"
  member              = "group:${each.key}"

  depends_on = [module.shared_vpc_lb]
}

resource "google_iap_web_backend_service_iam_member" "iap_user_access" {
  for_each = toset(var.iap_authorized_users)

  project             = var.service_project_id
  web_backend_service = var.iap_backend_service_name
  role                = "roles/iap.httpsResourceAccessor"
  member              = "user:${each.key}"

  depends_on = [module.shared_vpc_lb]
}

resource "google_cloud_run_service_iam_binding" "binding" {
  for_each = var.cloud_run
  project  = var.service_project_id
  location = each.value.location
  service  = each.value.service_name
  role     = "roles/run.invoker"
  members = [
    "serviceAccount:service-37685959056@gcp-sa-iap.iam.gserviceaccount.com",
  ]
}