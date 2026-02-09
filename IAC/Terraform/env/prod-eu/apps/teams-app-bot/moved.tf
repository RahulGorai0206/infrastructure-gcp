import {
  to = module.shared_vpc_lb.google_certificate_manager_dns_authorization.dns_auth["prod-eu-teams-app-cert-pre-dns-cutover"]
  id = "projects/rahul-management/locations/global/dnsAuthorizations/dns-auth-teams-app-services-prod-eu-rahuldev-co"
}

import {
  to = module.shared_vpc_lb.google_certificate_manager_certificate.managed_cert["prod-eu-teams-app-cert-pre-dns-cutover"]
  id = "projects/rahul-management/locations/global/certificates/prod-eu-teams-app-cert-pre-dns-cutover"
}

import {
  to = module.shared_vpc_lb.google_certificate_manager_dns_authorization.dns_auth["prod-eu-teams-app-cert"]
  id = "projects/rahul-management/locations/global/dnsAuthorizations/dns-auth-teams-app-services-rahul-eu"
}

import {
  to = module.shared_vpc_lb.google_certificate_manager_certificate.managed_cert["prod-eu-teams-app-cert"]
  id = "projects/rahul-management/locations/global/certificates/prod-eu-teams-app-cert"
}