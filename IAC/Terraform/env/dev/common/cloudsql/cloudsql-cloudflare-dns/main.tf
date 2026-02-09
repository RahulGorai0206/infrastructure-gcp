resource "cloudflare_dns_record" "cloudsql_a_records" {
  for_each = { for record in var.cloudsql_a_records : record.domain_name => record }

  zone_id = var.cloudflare_zone_id
  name    = each.value.domain_name
  content = local.db_ips[each.value.ip_address]
  type    = "A"
  ttl     = each.value.ttl
  proxied = each.value.proxied
}

# Remote state: For MySQL
data "terraform_remote_state" "mysql" {
  backend = "gcs"
  config = {
    bucket = var.backend_state_bucket
    prefix = var.mysql_state_prefix
  }
}

# Remote state: For PostgreSQL
data "terraform_remote_state" "postgresql" {
  backend = "gcs"
  config = {
    bucket = var.backend_state_bucket
    prefix = var.postgresql_state_prefix
  }
}

# Local map to resolve IP sources
locals {
  db_ips = {
    mysql_ip              = data.terraform_remote_state.mysql.outputs.mysql_primary_ip
    mysql_read_replica_ip = data.terraform_remote_state.mysql.outputs.replicas_instance_first_ip_addresses
    postgresql_ip         = data.terraform_remote_state.postgresql.outputs.postgresql_instance_ip
  }
}