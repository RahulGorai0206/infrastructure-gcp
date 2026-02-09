output "service_account_name" {
  value       = module.service_accounts["oauth-service"].email
  description = "Name of the created service account name"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["oauth-service"].service_name
  description = "Name of the created service"
}

output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : var.neg_name]
}

output "ext_load_balancer_ip_address" {
  description = "The public IP address of the load balancer."
  value       = module.shared_vpc_lb.load_balancer_ip_address
}

output "certificate_ids" {
  description = "A map of the fully qualified IDs of the created Certificate Manager certificates."
  value       = module.shared_vpc_lb.certificate_ids
}

output "certificate_names" {
  description = "A map of the GCP resource names of the created certificates."
  value       = module.shared_vpc_lb.certificate_names
}
