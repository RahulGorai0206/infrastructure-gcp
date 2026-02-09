resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each = toset(var.domain_names)

  name        = "prod-us-${replace(each.key, ".", "-")}-auth"
  description = "DNS Authorization for ${each.key}"
  domain      = each.key
  project     = var.host_project_id
  location    = var.location
}

resource "google_certificate_manager_certificate" "managed_cert" {
  name        = var.certificate_name
  description = var.certificate_description
  project     = var.host_project_id
  location    = var.location

  managed {
    domains = var.domain_names
    dns_authorizations = [
      for d in var.domain_names : google_certificate_manager_dns_authorization.dns_auth[d].id
    ]
  }
}

resource "google_certificate_manager_dns_authorization" "collabscore_dns_auth" {
  for_each = var.collabscore_certs

  name        = "prod-us-${replace(each.value.domain_name, ".", "-")}-auth"
  description = "DNS Authorization for ${each.value.domain_name}"
  domain      = each.value.domain_name
  project     = var.host_project_id
  location    = var.location
}

resource "google_certificate_manager_certificate" "collabscore_certs" {
  for_each = var.collabscore_certs

  name        = each.key
  description = each.value.description
  project     = var.host_project_id
  location    = var.location

  managed {
    domains = [each.value.domain_name]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.collabscore_dns_auth[each.key].id
    ]
  }
}

resource "google_certificate_manager_certificate_map" "certificate_map" {
  name        = var.certificate_map_name
  description = var.certificate_map_description
  project     = var.host_project_id
}

resource "google_certificate_manager_certificate_map_entry" "map_entry" {
  name         = "${var.ext_lb_name}-map-entry"
  description  = "Certificate map entry for ${var.ext_lb_name}"
  map          = google_certificate_manager_certificate_map.certificate_map.name
  certificates = [google_certificate_manager_certificate.managed_cert.id]
  hostname     = var.domain_names[0]
  project      = var.host_project_id
}

resource "google_certificate_manager_certificate_map_entry" "collabscore_map_entries" {
  for_each = var.collabscore_certs

  name         = "${replace(each.value.domain_name, ".", "-")}-entry"
  description  = "Certificate map entry for ${each.value.domain_name}"
  map          = google_certificate_manager_certificate_map.certificate_map.name
  certificates = [google_certificate_manager_certificate.collabscore_certs[each.key].id]
  hostname     = each.value.domain_name
  project      = var.host_project_id
}
