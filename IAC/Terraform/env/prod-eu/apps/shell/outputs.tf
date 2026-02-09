output "load_balancer_ip" {
  description = "The IP address of the load balancer."
  value       = module.static_apps_lb.load_balancer_ip_address
}

output "certificate_id" {
  description = "The ID of the SSL certificate."
  value       = module.static_apps_lb.certificate_id
}

output "url_map_id" {
  description = "The ID of the URL map."
  value       = module.static_apps_lb.url_map_id
}

output "backend_bucket_ids" {
  description = "The IDs of the backend GCS buckets."
  value       = module.static_apps_lb.backend_bucket_ids
}

output "hostnames" {
  description = "List of configured hostnames."
  value       = module.static_apps_lb.hostnames
}

output "cloudflare_dns_records" {
  description = "Map of Cloudflare DNS records created for the load balancer."
  value       = module.static_apps_lb.cloudflare_dns_records
}

