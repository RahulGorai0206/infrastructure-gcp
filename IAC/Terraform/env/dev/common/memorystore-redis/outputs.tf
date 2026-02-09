output "memorystore_instances" {
  value       = module.memorystore
  sensitive   = true
  description = "The configuration of the created MemoryStore Redis Instances"
}


output "redis_instance_details" {
  description = "A map of Redis instance names to their respective IP addresses."
  value = {
    for key, instance in module.memorystore :
    instance.instance_name => instance.instance_ip_address
  }
}

# output "read_endpoint_ip_address" {
#   description = "The IP address of the read-only endpoint of the instance, if it exists."
#   value       = google_redis_instance.default.read_endpoint
# }