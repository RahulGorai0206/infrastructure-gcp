
output "cloud_run_service_name" {
  value       = module.cloud_run_v2["collabscore"].service_name
  description = "Name of the created service"
}


output "service_account_name" {
  value       = module.service_accounts["collabscore"].email
  description = "Name of the created service account name"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : var.neg_name]
}



# Global Load balancer:
output "ext_load_balancer_ip_address" {
  description = "The public IP address of the load balancer."
  value       = module.shared_vpc_lb.ip_address
}




