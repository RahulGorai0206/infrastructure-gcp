resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = toset(var.domain_names)
  project     = var.host_project_id
  name        = "${var.certificate_name}-dns-auth-${replace(each.key, ".", "-")}"
  description = "DNS Authorization for ${each.key}"
  domain      = each.key
  location    = var.location
}

resource "google_certificate_manager_certificate" "managed_cert" {
  project     = var.host_project_id
  name        = var.certificate_name
  description = var.certificate_description
  location    = var.location

  managed {
    domains = var.domain_names
    dns_authorizations = [
      for auth in google_certificate_manager_dns_authorization.dns_auth : auth.id
    ]
  }

  lifecycle {
    create_before_destroy = true
  }
  depends_on = [google_certificate_manager_dns_authorization.dns_auth]
}

resource "google_certificate_manager_certificate_map" "cert_map" {
  project     = var.host_project_id
  name        = var.certificate_map_name
  description = var.certificate_map_description
  # location    = var.location
}

resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  for_each     = toset(var.domain_names)
  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map.name
  name         = "${var.certificate_map_name}-entry"
  description  = "Map entry for ${each.key}"
  hostname     = each.key
  certificates = [google_certificate_manager_certificate.managed_cert.id]
  # location    = var.location

  depends_on = [google_certificate_manager_certificate.managed_cert]
}

resource "google_certificate_manager_dns_authorization" "collabscore_dns_auth" {
  for_each = { for cert in var.collabscore_certs : cert.domain_name => cert }

  project     = var.host_project_id
  name        = "dns-auth-${replace(each.key, ".", "-")}"
  description = "collabscore DNS Authorization for ${each.key}"
  domain      = each.key # each.key is the domain_name
  location    = var.location
}

resource "google_certificate_manager_certificate" "collabscore_managed_cert" {
  for_each = var.collabscore_certs

  project     = var.host_project_id
  name        = each.key # The certificate name
  description = each.value.description
  location    = var.location

  managed {
    domains = [each.value.domain_name]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.collabscore_dns_auth[each.value.domain_name].id
    ]
  }
}

resource "google_certificate_manager_certificate_map_entry" "collabscore_cert_map_entry" {
  for_each = { for cert_name, cert_details in var.collabscore_certs : cert_details.domain_name => cert_name }

  project = var.host_project_id
  map     = google_certificate_manager_certificate_map.cert_map.name

  name        = "${replace(each.key, ".", "-")}-map-entry"
  description = "Map entry for ${each.key}"
  hostname    = each.key # each.key is the domain_name

  certificates = [google_certificate_manager_certificate.collabscore_managed_cert[each.value].id]

  depends_on = [google_certificate_manager_certificate.collabscore_managed_cert]
}
