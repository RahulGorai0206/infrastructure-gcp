locals {
  # Filter out instances with use_module_dns = true (DNS created by module instead)
  # This prevents for_each errors when module outputs are unknown for new instances
  dns_enabled_instances = {
    for key, config in var.redis_instances_config :
    key => config
    if !config.use_module_dns
  }

  primary_records = {
    for key, config in local.dns_enabled_instances :
    "${config.instance_name}-redis" => module.memorystore[key].instance_ip_address
  }

  replica_records = {
    for key, config in local.dns_enabled_instances :
    "${config.instance_name}-ro-redis" => module.memorystore[key].read_endpoint_ip_address
    if config.read_replicas_mode == "READ_REPLICAS_ENABLED"
  }

  all_dns_records = merge(local.primary_records, local.replica_records)
}

resource "cloudflare_dns_record" "redis_a_records" {
  for_each = local.all_dns_records
  zone_id  = var.cloudflare_zone_id
  name     = "${each.key}.rahuldev.co"
  content  = each.value

  type    = "A"
  ttl     = 1
  proxied = false
}
