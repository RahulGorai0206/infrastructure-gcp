# output "cloud_run_function_service_urls" {
#   description = "The URLs of the deployed Cloud Run Function services."
#   value = {
#     for service_name, service in google_cloud_run_v2_service.main :
#     service_name => service.uri
#   }
# }

# output "cloud_run_function_service_ids" {
#   description = "The IDs of the deployed Cloud Run Function services."
#   value = {
#     for service_name, service in google_cloud_run_v2_service.main :
#     service_name => service.id
#   }
# }


# output "service_account_name" {
#   value       = module.service_accounts["auto-desk-booking-scheduled-job-staging"].email
#   description = "Name of the created service account name"
# }