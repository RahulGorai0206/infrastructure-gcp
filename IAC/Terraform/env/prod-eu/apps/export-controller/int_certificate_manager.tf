# resource "google_certificate_manager_dns_authorization" "int_cert_dns_auth" {
#   for_each = toset(var.int_domain_names)
#   project  = var.host_project_id
#   name        = "regional-cert-dns-auth-${replace(each.key, ".", "-")}"
#   type        = "PER_PROJECT_RECORD"
#   description = "DNS authorization for ${each.key}"
#   domain      = each.key
#   location    = var.region
# }

# # Creates a regional, Google-managed certificate for your domains.
# resource "google_certificate_manager_certificate" "int_cert" {
#   project     = var.host_project_id
#   name        = var.int_certificate_name
#   description = var.certificate_description
#   location    = var.region 

#   managed {
#     domains = var.int_domain_names
#     dns_authorizations = [
#       for auth in google_certificate_manager_dns_authorization.int_cert_dns_auth: auth.id
#     ]
#   }
# }


