output "cloud_run_service_name" {
  value       = module.cloud_run_v2["export-generator"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["export-generator"].email
  description = "Name of the created service account name"
}

output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : var.neg_name]
}

# 

# 

output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
