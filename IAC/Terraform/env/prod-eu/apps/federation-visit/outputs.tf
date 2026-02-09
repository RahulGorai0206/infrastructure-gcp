output "cloud_run_service_name" {
  value       = module.cloud_run_v2["federation-visit"].service_name
  description = "Name of the created service"
}

output "federation-visit-service_account_name" {
  value       = module.service_accounts["federation-visit"].email
  description = "Name of the created service account name for federation-visit"
}

output "federation-visit-service-batch-cron-service_account_name" {
  value       = module.service_accounts["federation-visit-service-batch-cron"].email
  description = "Name of the created service account name for federation-visit-service-batch-cron"
}

# output "created_scheduler_jobs" {
#   description = "A map of the created Cloud Scheduler jobs and their attributes."
#   value = {
#     for key, job in module.scheduler_jobs : key => {
#       id         = job.scheduler_job_id
#       name       = job.scheduler_job_name
#       schedule   = job.scheduler_job_schedule
#       state      = job.scheduler_job_state
#       target_uri = job.scheduler_job_target_uri
#     }
#   }
# }

output "cloud_run_job_ids" {
  description = "Map of Cloud Run Job IDs by job name."
  value       = { for k, v in module.cloud_run_jobs : k => v.id }
}

# output "cloud_run_job_id" {
#   description = "The full Cloud Run Job ID for service."
#   value       = module.cloud_run_jobs["federation-visit-service-batch-job"].id
# }

output "serverless_neg_names" {
  description = "A list of the names of the created Serverless NEGs."
  value       = [for key in keys(var.serverless_negs) : "${var.neg-name}"]
}

output "load_balancer_ip_address" {
  description = "The internal IP address of the load balancer."
  value       = module.internal_lb.load_balancer_ip_address
}

output "created_certificate_ids" {
  description = "A map of the logical certificate names to their full GCP resource IDs."
  value       = module.internal_lb.certificate_ids
}