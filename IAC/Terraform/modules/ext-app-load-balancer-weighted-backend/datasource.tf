data "google_secret_manager_secret_version" "oauth2_client_id" {
  for_each = {
    for k, v in var.backend_services : k => v
    if try(v.iap.enabled, false)
    && try(v.iap.oauth2_client_id != null && v.iap.oauth2_client_id != "", false)
  }

  secret  = each.value.iap.oauth2_client_id
  project = var.service_project_id
}

data "google_secret_manager_secret_version" "oauth2_client_secret" {
  for_each = {
    for k, v in var.backend_services : k => v
    if try(v.iap.enabled, false)
    && try(v.iap.oauth2_client_secret != null && v.iap.oauth2_client_secret != "", false)
  }

  secret  = each.value.iap.oauth2_client_secret
  project = var.service_project_id
}