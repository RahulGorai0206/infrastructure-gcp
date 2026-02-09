resource "google_certificate_manager_dns_authorization" "dns_auth" {
  for_each    = var.managed_certificates
  project     = var.host_project_id
  name        = "dns-auth-${replace(each.value.domain_name, ".", "-")}"
  description = "DNS Authorization for ${each.value.domain_name}"
  domain      = each.value.domain_name
  location    = var.location
}

resource "google_certificate_manager_certificate" "managed_cert" {
  for_each    = var.managed_certificates
  project     = var.host_project_id
  name        = each.key
  description = each.value.description
  location    = var.location

  managed {
    domains = [each.value.domain_name]
    dns_authorizations = [
      google_certificate_manager_dns_authorization.dns_auth[each.key].id
    ]
  }
  lifecycle {
    create_before_destroy = true
  }
}

resource "google_certificate_manager_certificate_map" "cert_map" {
  project     = var.host_project_id
  name        = var.certificate_map_name
  description = var.certificate_map_description
}

resource "google_certificate_manager_certificate_map_entry" "cert_map_entry" {
  for_each     = var.managed_certificates
  project      = var.host_project_id
  map          = google_certificate_manager_certificate_map.cert_map.name
  name         = "${var.certificate_map_name}-entry-${replace(each.value.domain_name, ".", "-")}"
  description  = "Map entry for ${each.value.domain_name}"
  hostname     = each.value.domain_name
  certificates = [google_certificate_manager_certificate.managed_cert[each.key].id]
}