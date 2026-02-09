# output "cloud_run_service_name" {
#   value       = module.cloud_run_v2["hcm-hub-web"].service_name
#   description = "Name of the created service"
# }

output "service_account_name" {
  value       = module.service_accounts["hcm-hub-web"].email
  description = "Name of the created service account name"
}

# Serverless Negs:
output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.ext_lb_name}-${key}"]
}

# Global Cerificates:
output "certificate_id" {
  description = "The fully qualified ID of the Certificate Manager certificate."
  value       = google_certificate_manager_certificate.managed_cert.id
}

output "certificate_managed_domains" {
  description = "The list of domains this certificate is managing."
  value       = google_certificate_manager_certificate.managed_cert.managed[0].domains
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

# Internal certificates:

# Internal Load balancers:
output "int_load_balancer_ip_address" {
  description = "The IP address of the regional internal load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}

# Pub/sub topics:
output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}
