output "cloud_run_service_name" {
  value       = module.cloud_run_v2["federation-insights"].service_name
  description = "Name of the created service"
}

# output "service_account_name" {
#   value       = module.service_accounts["federation-insights"].email
#   description = "Name of the created service account name"
# }

# Internal certificates:

# Internal Load balancers:
output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}
