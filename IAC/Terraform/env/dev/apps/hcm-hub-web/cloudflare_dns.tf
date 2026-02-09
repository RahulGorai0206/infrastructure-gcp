# ------------------------------------------------------------------
# Terraform for External LB DNS record creation on cloudflare.
# ------------------------------------------------------------------

# Create CNAME records for certificate manager External LB DNS authorization validation
resource "cloudflare_dns_record" "external_lb_certificate_validation" {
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
resource "cloudflare_dns_record" "external_lb_record" {
  for_each = toset(var.domain_names)

  zone_id = var.cloudflare_zone_id
  name    = each.value
  content = module.shared_vpc_lb.ip_address
  type    = "A"
  ttl     = 1
  proxied = true # Proxied through Cloudflare for security and performance
}

# ------------------------------------------------------------------
# Terraform for Internal LB DNS record creation on cloudflare.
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
  for_each = toset(var.int_domain_names)
  zone_id  = var.cloudflare_zone_id
  name     = each.key
  content  = module.regional_internal_lb.load_balancer_ip_address

  type    = "A"
  ttl     = 1 # 1 = Automatic TTL
  proxied = false
}