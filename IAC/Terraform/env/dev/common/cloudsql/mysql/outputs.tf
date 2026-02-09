output "instance_self_link" {
  value       = module.mysql
  sensitive   = true
  description = "The URI of the master instance"
}

output "mysql_primary_hostname" {
  description = "The hostname of the primary MySQL instance from the 'mysql' module."
  value       = module.mysql.mysql_01.instance_name
}

output "mysql_primary_ip" {
  description = "The private IP address of the primary MySQL instance from the 'mysql' module."
  value       = module.mysql.mysql_01.private_ip_address
}

// Replicas

output "replicas_instance_first_ip_addresses" {
  description = "The private IP address of the replica MySQL instance from the 'mysql replica' module."
  value       = module.mysql.mysql_01.replicas_instance_first_ip_addresses[0]
}