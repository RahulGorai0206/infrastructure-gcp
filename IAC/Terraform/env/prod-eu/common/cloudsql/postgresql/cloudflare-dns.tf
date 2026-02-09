locals {
  target_key      = "postgresql_common_service_02"
  target_instance = module.postgresql_instance[local.target_key]
}

resource "cloudflare_dns_record" "load_balancer" {
  zone_id = var.cloudflare_zone_id
  name    = "apps-db.rahul.eu"
  content = local.target_instance.private_ip_address
  type    = "A"
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "read_replica_instance" {
  count   = length(local.target_instance.replicas_instance_first_ip_addresses) > 0 ? 1 : 0
  zone_id = var.cloudflare_zone_id
  name    = "apps-db-ro.rahul.eu"
  content = local.target_instance.replicas_instance_first_ip_addresses[0][0].ip_address
  type    = "A"
  ttl     = 1
  proxied = false
}
