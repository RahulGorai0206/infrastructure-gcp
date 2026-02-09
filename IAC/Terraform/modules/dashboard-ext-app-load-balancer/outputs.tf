output "load_balancer_ip_address" {
  description = "The IP address of the dashboard load balancer."
  value       = google_compute_global_address.default.address
}