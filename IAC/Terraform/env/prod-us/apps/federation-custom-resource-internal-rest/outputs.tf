# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : var.neg_name]
}

# Internal certificates:

# Internal Load balancers:
output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}
