output "load_balancer_ip_address" {
  description = "The IP address of the dashboard load balancer."
  value       = google_compute_global_address.default.address
}

output "certificate_ids" {
  description = "A map of the fully qualified IDs of the created Certificate Manager certificates, keyed by their logical name."
  value = {
    for key, cert in google_certificate_manager_certificate.managed_cert : key => cert.id
  }
}

output "certificate_names" {
  description = "A map of the GCP resource names of the created certificates, keyed by their logical name."
  value = {
    for key, cert in google_certificate_manager_certificate.managed_cert : key => cert.name
  }
}

output "certificate_managed_domains" {
  description = "A map of the domains managed by each certificate, keyed by the certificate's logical name."
  value = {
    for key, cert in google_certificate_manager_certificate.managed_cert : key => cert.managed[0].domains
  }
}

output "certificate_map_name" {
  description = "The name of the certificate map resource."
  value       = google_certificate_manager_certificate_map.cert_map.name
}

output "backend_service_names" {
  description = "A list of the names of the created backend services."
  value       = [for service in google_compute_backend_service.services : service.name]
}