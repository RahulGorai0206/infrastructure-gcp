# output "artifact_registry_details" {
#   value       = module.artifact_registry["repo_01"].repo_name
#   description = "The details of the Artifact Registry"
# }

output "cloud_run_service_name" {
  value       = module.cloud_run_v2["image-service"].service_name
  description = "Name of the created service"
}

# output "custom_role_name" {
#   value       = module.custom_roles["image-service"]
#   description = "Name of the created custom role name"
# }

output "service_account_name" {
  value       = module.service_accounts["image-service"].email
  description = "Name of the created service account name"
}

output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.neg-name}"]
}

output "load_balancer_ip_address" {
  description = "The IP address of the dashboard load balancer."
  value       = module.shared_vpc_lb.load_balancer_ip_address
}

output "created_certificate_details" {
  description = "Details of the certificates created by the load balancer module."
  value = {
    ids     = module.shared_vpc_lb.certificate_ids
    domains = module.shared_vpc_lb.certificate_managed_domains
  }
}

output "topic_names" {
  value       = [for k, v in module.pubsub : v.topic]
  description = "The name of the Pub/Sub topic created"
}

output "int_load_balancer_ip_address" {
  description = "The internal IP address of the load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}

output "created_certificate_ids" {
  description = "A map of the logical certificate names to their full GCP resource IDs."
  value       = module.internal_lb.certificate_ids
}
