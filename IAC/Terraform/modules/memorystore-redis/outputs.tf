output "id" {
  description = "The memorystore instance ID."
  value       = google_redis_instance.default.id
}

output "host" {
  description = "The IP address of the instance."
  value       = google_redis_instance.default.host
}

output "port" {
  description = "The port number of the exposed Redis endpoint."
  value       = google_redis_instance.default.port
}

output "read_endpoint" {
  description = " The IP address of the exposed readonly Redis endpoint."
  value       = google_redis_instance.default.read_endpoint
}

output "region" {
  description = "The region the instance lives in."
  value       = google_redis_instance.default.region
}

output "current_location_id" {
  description = "The current zone where the Redis endpoint is placed."
  value       = google_redis_instance.default.current_location_id
}

output "persistence_iam_identity" {
  description = "Cloud IAM identity used by import/export operations. Format is 'serviceAccount:'. May change over time"
  value       = google_redis_instance.default.persistence_iam_identity
}

output "auth_string" {
  description = "AUTH String set on the instance. This field will only be populated if auth_enabled is true."
  value       = google_redis_instance.default.auth_string
  sensitive   = true
}

output "server_ca_certs" {
  description = "List of server CA certificates for the instance"
  value       = google_redis_instance.default.server_ca_certs
  sensitive   = false
}

# ---------- IP Address and Host Name Export ---------------------
output "instance_ip_address" {
  description = "The IP address of the Redis instance host."
  value       = google_redis_instance.default.host
}

output "instance_name" {
  description = "The name of the Redis instance."
  value       = google_redis_instance.default.name
}

output "instance" {
  description = "The full Redis instance object."
  value       = google_redis_instance.default
}

output "read_endpoint_ip_address" {
  description = "The IP address of the read-only endpoint of the instance, if it exists."
  value       = google_redis_instance.default.read_endpoint
}

output "dns_record_name" {
  description = "The DNS record name created for this instance, if create_dns_record is true."
  value       = var.create_dns_record ? "${var.name}-redis.${var.dns_domain}" : null
}