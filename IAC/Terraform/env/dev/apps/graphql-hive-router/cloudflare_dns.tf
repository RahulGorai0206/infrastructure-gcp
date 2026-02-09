# ------------------------------------------------------------------
# Terraform for graphql-hive-router External LB DNS record creation on cloudflare.
# ------------------------------------------------------------------

# Create CNAME records for certificate manager DNS authorization validation
resource "cloudflare_dns_record" "certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.dns_auth

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false # DNS-only, not proxied through Cloudflare
  lifecycle {
    ignore_changes = all
  }
}

# Create A record for the external load balancer
resource "cloudflare_dns_record" "load_balancer" {
  for_each = toset(var.domain_names)

  zone_id = var.cloudflare_zone_id
  name    = each.value
  content = module.shared_vpc_lb.ip_address
  type    = "A"
  ttl     = 1
  proxied = true # Proxied through Cloudflare for security and performance
}

# ------------------------------------------------------------------
# Terraform for graphql-hive-router Internal LB DNS record creation on cloudflare.
# ------------------------------------------------------------------

# Create CNAME records for certificate manager Internal LB DNS authorization validation
resource "cloudflare_dns_record" "internal_lb_certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.int_cert_dns_auth

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = "CNAME"
  ttl     = 60
  proxied = false # DNS-only, not proxied through Cloudflare
  lifecycle {
    ignore_changes = all
  }
}

# Create A record for the internal load balancer
resource "cloudflare_dns_record" "internal_lb_dns" {
  for_each = var.int_certificates
  zone_id  = var.cloudflare_zone_id
  name     = each.value.domain_name
  content  = module.regional_internal_lb.load_balancer_ip_address

  type    = "A"
  ttl     = 1 # 1 = Automatic TTL
  proxied = false
}