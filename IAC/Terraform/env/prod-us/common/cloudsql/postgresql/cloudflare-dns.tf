locals {
  target_key         = "postgres_prod"
  target_instance    = module.postgresql_instance[local.target_key]
  scheduler_key      = "scheduler_prod"
  scheduler_instance = module.postgresql_instance[local.scheduler_key]
}

resource "cloudflare_dns_record" "load_balancer" {
  zone_id = var.cloudflare_zone_id
  name    = "apps-prod-cluster-db.rahul.com"
  content = local.target_instance.private_ip_address
  type    = "A"
  ttl     = 60
  proxied = false
}

resource "cloudflare_dns_record" "read_replica_instance" {
  # count   = length(local.target_instance.replicas_instance_first_ip_addresses) > 0 ? 1 : 0
  zone_id = var.cloudflare_zone_id
  name    = "apps-prod-cluster-db-ro.rahul.com"
  content = local.target_instance.replicas_instance_first_ip_addresses[0][0].ip_address
  type    = "A"
  ttl     = 60
  proxied = false
}

resource "cloudflare_dns_record" "scheduler_prod" {
  zone_id = var.cloudflare_zone_id
  name    = "scheduler-prod-db.rahul.com"
  content = local.scheduler_instance.private_ip_address
  type    = "A"
  ttl     = 60
  proxied = false
}
