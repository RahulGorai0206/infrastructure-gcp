data "google_secret_manager_secret_version" "cloudflare_api_token" {
  secret  = var.cloudflare_api_token_secret_name
  version = "latest"
  project = var.service_project_id
}

# Create CNAME records for certificate manager DNS authorization validation
resource "cloudflare_dns_record" "certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.dns_auth

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = each.value.dns_resource_record[0].type
  ttl     = 60
  proxied = false
  lifecycle {
    ignore_changes = all
  }
}

resource "cloudflare_dns_record" "collabscore_certificate_validation" {
  for_each = google_certificate_manager_dns_authorization.collabscore_dns_auth

  zone_id = var.cloudflare_zone_id
  name    = each.value.dns_resource_record[0].name
  content = each.value.dns_resource_record[0].data
  type    = each.value.dns_resource_record[0].type
  ttl     = 60
  proxied = false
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
