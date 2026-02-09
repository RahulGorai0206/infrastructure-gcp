output "cloud_run_service_name" {
  value       = module.cloud_run_v2["export-generator"].service_name
  description = "Name of the created service"
}

output "service_account_name" {
  value       = module.service_accounts["export-generator"].email
  description = "Name of the created service account name"
}

# output "internal_dns_authorizations" {
#   description = "A map of domain names to the CNAME records that must be created in your DNS provider to prove domain ownership for the internal certificate."
#   value = {
#     for domain, auth in google_certificate_manager_dns_authorization.int_cert_dns_auth : domain => {
#       cname_name  = auth.dns_resource_record[0].name
#       cname_value = auth.dns_resource_record[0].data
#     }
#   }
# }

# output "internal_certificate_names" {
#   description = "A list of the names of the regional Google-managed certificates."
#   value       = [for cert in google_certificate_manager_certificate.int_cert : cert.name]
# }

output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
