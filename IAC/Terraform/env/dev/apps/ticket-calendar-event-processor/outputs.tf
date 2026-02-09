output "artifact_registry_details" {
  value       = module.app_docker_registry["repo_01"].repo_name
  description = "The details of the Artifact Registry"
}

# output "cloud_run_service_name" {
#   value       = module.cloud_run_v2["ticket-calendar-event-processor"].service_name
#   description = "Name of the created service"
# }

# output "custom_role_name" {
#   value       = module.custom_roles["ticket-calendar-event-processor"].custom_role_id
#   description = "Name of the created custom role name"
# }

output "service_account_name" {
  value       = module.service_accounts["ticket-calendar-event-processor"].email
  description = "Name of the created service account name"
}

# output "serverless_neg_names" {
#   description = "A list of the names of the created Serverless NEGs."
#   value       = [for key in keys(var.serverless_negs) : "${var.name}-${key}"]
# }

# output "certificate_id" {
#   description = "The fully qualified ID of the Certificate Manager certificate."
#   value       = google_certificate_manager_certificate.managed_cert.id
# }

# output "certificate_managed_domains" {
#   description = "The list of domains this certificate is managing."
#   value       = google_certificate_manager_certificate.managed_cert.managed[0].domains
# }

# # output "certificate_provisioning_status" {
# #   description = "The current provisioning status of the managed certificate (e.g., PROVISIONING, ACTIVE, FAILED)."
# #   value       = google_certificate_manager_certificate.managed_cert.managed[0].state
# # }

# output "load_balancer_ip_address" {
#   description = "The public IP address of the load balancer."
#   value       = module.shared_vpc_lb.ip_address
# }

# output "dns_records_for_cloudflare" {
#   description = "A map of CNAME records to create in Cloudflare. The key is the domain name."
#   value = {
#     for domain, auth in google_certificate_manager_dns_authorization.dns_auth : domain => {
#       cname_name  = auth.dns_resource_record[0].name
#       cname_value = auth.dns_resource_record[0].data
#     }
#   }
# }

# output "certificate_provisioning_status" {
#   description = "The current provisioning status of the managed certificate (e.g., AUTHORIZING, PROVISIONING, ACTIVE)."
#   value       = google_certificate_manager_certificate.managed_cert.managed[0].state
# }

# output "certificate_name" {
#   description = "The name of the certificate resource."
#   value       = google_certificate_manager_certificate.managed_cert.name
# }

# output "topic_names" {
#   value       = [for k, v in module.pubsub : v.topic]
#   description = "The name of the Pub/Sub topic created"
# }