output "load_balancer_ip_address" {
  description = "The IP address of the dashboard load balancer."
  value       = module.static_site_lb.load_balancer_ip_address
}

output "created_certificate_details" {
  description = "Details of the certificates created by the load balancer module."
  value = {
    ids     = module.static_site_lb.certificate_ids
    domains = module.static_site_lb.certificate_managed_domains
  }
}
