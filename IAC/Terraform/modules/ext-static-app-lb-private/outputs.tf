output "load_balancer_ip_address" {
  description = "The static IP address of the load balancer"
  value       = google_compute_global_address.default.address
}

output "backend_service_ids" {
  description = "Map of hostnames to their backend service IDs"
  value = {
    for hostname, backend in google_compute_backend_service.backends : hostname => backend.id
  }
}

output "service_account_emails" {
  description = "Map of hostnames to their service account emails"
  value = {
    for hostname, sa in google_service_account.bucket_service_accounts : hostname => sa.email
  }
}

output "hmac_access_ids" {
  description = "Map of hostnames to their HMAC access IDs (NOT the secret keys)"
  value = {
    for hostname, hmac in google_storage_hmac_key.bucket_hmac_keys : hostname => hmac.access_id
  }
}

output "certificate_id" {
  description = "The ID of the managed SSL certificate"
  value       = google_certificate_manager_certificate.managed_cert.id
}

output "url_map_id" {
  description = "The ID of the URL map"
  value       = google_compute_url_map.default.id
}

output "hostnames" {
  description = "List of configured hostnames"
  value       = keys(var.hostname_bucket_map)
}

output "cloudflare_dns_records" {
  description = "Map of Cloudflare DNS records created for the load balancer"
  value = {
    for domain, record in cloudflare_dns_record.load_balancer : domain => {
      name    = record.name
      content = record.content
      type    = record.type
      proxied = record.proxied
    }
  }
}

output "network_endpoint_groups" {
  description = "Map of hostnames to their network endpoint group details"
  value = {
    for hostname, neg in google_compute_global_network_endpoint_group.storage_negs : hostname => {
      id   = neg.id
      name = neg.name
    }
  }
}

