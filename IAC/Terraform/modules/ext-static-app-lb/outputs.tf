output "load_balancer_ip_address" {
  description = "The IP address of the static app load balancer."
  value       = google_compute_global_address.default.address
}

output "backend_bucket_ids" {
  description = "Map of hostnames to their backend bucket IDs."
  value = {
    for hostname, bucket in google_compute_backend_bucket.buckets : hostname => bucket.id
  }
}

output "certificate_id" {
  description = "The ID of the managed SSL certificate."
  value       = google_certificate_manager_certificate.managed_cert.id
}

output "url_map_id" {
  description = "The ID of the URL map."
  value       = local.is_map_not_empty ? google_compute_url_map.default[0].id : null
}

output "hostnames" {
  description = "List of configured hostnames."
  value       = keys(var.hostname_bucket_map)
}

output "cloudflare_dns_records" {
  description = "Map of Cloudflare DNS records created for the load balancer."
  value = {
    for domain, record in cloudflare_dns_record.load_balancer : domain => {
      name    = record.name
      content = record.content
      proxied = record.proxied
    }
  }
}
