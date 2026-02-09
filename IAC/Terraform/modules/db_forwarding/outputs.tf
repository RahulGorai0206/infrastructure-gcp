output "project_id" {
  description = "GCP Project ID for db_forwarding"
  value       = data.google_project.db_forwarding.project_id
}

output "service_account_email" {
  description = "Email of the created service account"
  value       = google_service_account.db_forwarding_sa.email
}

output "service_account_name" {
  description = "Name of the created service account"
  value       = google_service_account.db_forwarding_sa.name
}

output "vm_name" {
  description = "Name of the created VM instance"
  value       = google_compute_instance.db_forwarding_vm.name
}

output "vm_id" {
  description = "ID of the created VM instance"
  value       = google_compute_instance.db_forwarding_vm.id
}

output "vm_internal_ip" {
  description = "Internal IP address of the VM"
  value       = google_compute_instance.db_forwarding_vm.network_interface[0].network_ip
}

output "vm_external_ip" {
  description = "External IP address of the VM (if any)"
  value       = length(google_compute_instance.db_forwarding_vm.network_interface[0].access_config) > 0 ? google_compute_instance.db_forwarding_vm.network_interface[0].access_config[0].nat_ip : null
}

output "disk_name" {
  description = "Name of the boot disk"
  value       = google_compute_disk.db_forwarding_boot_disk.name
}

output "disk_id" {
  description = "ID of the boot disk"
  value       = google_compute_disk.db_forwarding_boot_disk.id
}

output "firewall_rule_iap" {
  description = "Name of the IAP SSH firewall rule"
  value       = google_compute_firewall.db_forwarding_iap_ssh.name
}

output "firewall_rule_internal" {
  description = "Name of the internal database firewall rule"
  value       = google_compute_firewall.db_forwarding_internal_db.name
}
