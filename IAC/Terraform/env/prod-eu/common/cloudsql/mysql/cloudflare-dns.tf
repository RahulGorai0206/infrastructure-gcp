locals {
  target_key      = "mysql_02"
  target_instance = module.mysql[local.target_key]
}

resource "cloudflare_dns_record" "load_balancer" {
  zone_id = var.cloudflare_zone_id
  name    = "rahul-production-db.rahul.eu"
  content = local.target_instance.private_ip_address
  type    = "A"
  ttl     = 1
  proxied = false
}

resource "cloudflare_dns_record" "read_replica_instance" {
  count   = length(local.target_instance.replicas_instance_first_ip_addresses) > 0 ? 1 : 0
  zone_id = var.cloudflare_zone_id
  name    = "rahul-production-db-ro.rahul.eu"
  content = local.target_instance.replicas_instance_first_ip_addresses[0]
  type    = "A"
  ttl     = 1
  proxied = false
}