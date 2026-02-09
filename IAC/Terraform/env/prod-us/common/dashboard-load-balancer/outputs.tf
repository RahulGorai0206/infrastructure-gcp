output "load_balancer_ip_address" {
  description = "The IP address of the dashboard load balancer."
  value       = module.dashboard_load_balancer.load_balancer_ip_address
}
