output "load_balancer_ip_address" {
  description = "The internal IP address of the load balancer."
  value       = local.int_static_address
}

output "certificate_ids" {
  description = "A map of the logical certificate names to their full GCP resource IDs."
  value = {
    for key, cert in google_certificate_manager_certificate.int_cert : key => cert.id
  }
}