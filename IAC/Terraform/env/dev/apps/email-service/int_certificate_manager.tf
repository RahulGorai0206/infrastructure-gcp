# resource "google_certificate_manager_dns_authorization" "default" {
#   for_each    = toset(var.domain_names)
#   project     = var.host_project_id
#   name        = "regional-cert-dns-auth-${replace(each.key, ".", "-")}"
#   description = "DNS authorization for ${each.key}"
#   domain      = each.key
# }

# resource "google_certificate_manager_certificate" "default" {
#   project     = var.host_project_id
#   name        = var.certificate_name
#   description = "Regional certificate for internal load balancer"
#   scope       = "REGIONAL"

#   managed {
#     domains = var.domain_names
#     dns_authorizations = [
#       for auth in google_certificate_manager_dns_authorization.default : auth.id
#     ]
#   }
# }
