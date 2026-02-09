output "compute_instances" {
  description = "List of compute instance names created."
  value       = [for k, v in module.compute_instance : v.name[0]]
}
