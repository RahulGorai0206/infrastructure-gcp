output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["teams-app-ui"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["teams-app-ui"].email
  description = "Name of the created service account name"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.neg-name}"]
}


# --- Certificate Outputs (Map for Multiple Certificates) ---
output "certificate_ids" {
  description = "A map of logical certificate names to their fully qualified Certificate Manager IDs."
  value = {
    for key, cert in google_certificate_manager_certificate.managed_cert : key => cert.id
  }
}

# --- Certificate Map Output (Single Shared Map) ---
output "certificate_map_name" {
  description = "The name of the single, shared certificate map."
  value       = google_certificate_manager_certificate_map.cert_map.name
}

output "certificate_map_id" {
  description = "The fully qualified ID of the single, shared certificate map. This is often used to attach to a load balancer."
  value       = google_certificate_manager_certificate_map.cert_map.id
}

# Global Load balancer:
output "ext_load_balancer_ip_address" {
  description = "The public IP address of the load balancer."
  value       = module.shared_vpc_lb.ip_address
}

output "dns_records_for_cloudflare" {
  description = "A map of CNAME records to create in Cloudflare. The key is the domain name."
  value = {
    for domain, auth in google_certificate_manager_dns_authorization.dns_auth : domain => {
      cname_name  = auth.dns_resource_record[0].name
      cname_value = auth.dns_resource_record[0].data
    }
  }
}