output "artifact_registry_details" {
  value       = module.app_docker_registry["federation-custom-resource-internal-rest"].repo_name
  description = "The details of the Artifact Registry"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.neg-name}"]
}

# Internal certificates:
output "internal_dns_authorizations" {
  description = "A map of domain names to the CNAME records that must be created in your DNS provider to prove domain ownership for the internal certificate."
  value = {
    for domain, auth in google_certificate_manager_dns_authorization.int_cert_dns_auth : domain => {
      cname_name  = auth.dns_resource_record[0].name
      cname_value = auth.dns_resource_record[0].data
    }
  }
}

output "internal_certificate_names" {
  description = "A list of the names of the regional Google-managed certificates."
  value       = [for cert in google_certificate_manager_certificate.int_cert : cert.name]
}


# Internal Load balancers:
output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.regional_internal_lb.load_balancer_ip_address
}