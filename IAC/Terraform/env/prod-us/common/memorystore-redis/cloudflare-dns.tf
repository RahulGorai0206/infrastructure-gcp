locals {
  # Use config variable for keys (static) and module output for values
  # This allows Terraform to know all keys at plan time
  primary_records = {
    for key, config in var.redis_instances_config :
    "${config.instance_name}-redis" => module.memorystore[key].instance_ip_address
  }

  replica_records = {
    for key, config in var.redis_instances_config :
    "${config.instance_name}-ro-redis" => module.memorystore[key].read_endpoint_ip_address
    if config.read_replicas_mode == "READ_REPLICAS_ENABLED"
  }

  all_dns_records = merge(local.primary_records, local.replica_records)
}

resource "cloudflare_dns_record" "redis_a_records" {
  for_each = local.all_dns_records
  zone_id  = var.cloudflare_zone_id
  name     = "${each.key}.rahul.com"
  content  = each.value

  type    = "A"
  ttl     = 60
  proxied = false
}
